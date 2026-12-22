
local M          = class()
local TimerTable = require "Common/TimerTable"
local WaitTime   = 10

InternalEvt.on_yinwu_spine_trigger = "on_yinwu_spine_trigger"

local win_key = "yinwu_sp_in_window"
local cloth_key = "yinwu_sp_in_cloth"

function M:ctor(go,parent,preivew)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = nil
    self.skeleton         = nil
    self.in_window        = true
    self.in_cloth         = true
    self.delegate         = nil
    self.trigger_next     = true
    self.countTimer       = nil
    self.timerTable       = nil
    self.origin_pos       = nil
    self.isOnDrag         = false
    self.preivew          = preivew
    self.ringTiggerBox    = {}
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    self.uiCamera = GameModules.UIMgr:GetCamera()
    local elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton = elemsBinder.skeleton
    if not self.preivew then
        local state1 = csharp.PlayerPrefs.GetInt(win_key,0)
        if state1 == 1 then
            self.in_window = false
        end
        local state2 = csharp.PlayerPrefs.GetInt(cloth_key,0)
        if state2 == 1 then
            self.in_cloth = false
        end
        local idle_name = self:GetAnimName("IDLE")
        self.skeleton.AnimationState:SetAnimation(0,idle_name,true)
    end
    self.elemsBinder = elemsBinder
  
    self.origin_pos = elemsBinder.ringNode.localPosition
    elemsBinder.ringNode.gameObject:SetActive(false)
    self.ringTiggerBox = elemsBinder.ringBox
    self.timerTable = TimerTable.new()
end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfOnDrag(self, elemsBinder.ringNode.gameObject, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Trigger(body_part)
    if self.preivew then
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete - self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.trigger_next = true
    else
        if not self.trigger_next then
            return
        end
    end


    self.trigger_next = false
    if body_part == EnumDefine.BodyPartType.Head then
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        local trs_name = self:GetAnimName("IDLE2")
        self.delegate = function(track)
            self:OnTransAnimationDone(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,trs_name,false)
        self:PlaySound("se_skin_1001505_guzhang")
    end

    if body_part == EnumDefine.BodyPartType.Chest then
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        local trans_name = self:GetAnimName("HEAD-FUZHUANG")
        self.delegate = function(track)
            self:OnClothAnimationDone(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,trans_name,false)
        if not self.in_cloth then
            self:PlaySound("se_skin_1001505_wanzheng")
        else
            self:PlaySound("se_skin_1001505_touming")
        end
    end

    if body_part == EnumDefine.BodyPartType.Buttocks then
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        local anim_name = self:GetAnimName("HEAD2")
        self.delegate = function(track)
            self:OnButtockAnimationDone(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        self:PlaySound("se_skin_1001505_head_2")
    end

    if body_part == EnumDefine.BodyPartType.Mechanism then
        --游戏机制
        local elemsBinder = self.elemsBinder
        self.spineInteractive:SetSkinGameState(true)
        local anim_name = self:GetAnimName("HEAD1-1")
        self.delegate = function(track)
            self:OnMechanismAnimationDone(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        self:PlaySound("se_skin_1001505_guzhang")
        self.timerTable:Append(function ()
            elemsBinder.ringNode.gameObject:SetActive(true)
            elemsBinder.ringNode.localPosition = self.origin_pos
            elemsBinder.ringIk.localPosition = self.origin_pos
        end,1,1)
    end
end

function M:GetAnimName(name)
    local str1 = ""
    local str2 = ""
    if self.in_window then
        str1 = "kuang-kai"
    else
        str1 = "kuang-guan"
    end
    if self.in_cloth then
        str2 = "FUZHUANG-1"
    else
        str2 = "FUZHUANG-2"
    end
    local final_name = string.format("%s/%s/%s",str1,str2,name)
    return final_name
end

function M:OnTransAnimationDone(track)
    self.in_window = not self.in_window
    local state = self.in_window and 0 or 1
    if not self.preivew then
        csharp.PlayerPrefs.SetInt(win_key,state)
    end
  
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local idle_name = self:GetAnimName("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,idle_name,true)
    self.spineInteractive:SetInterLevel(nil)
    self.trigger_next = true
end

function M:OnBlingAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
end

function M:OnClothAnimationDone(track)
    self.in_cloth = not self.in_cloth
    local state = self.in_cloth and 0 or 1
    if not self.preivew then
        csharp.PlayerPrefs.SetInt(cloth_key,state) 
    end

    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local idle_name = self:GetAnimName("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,idle_name,true)
    self.trigger_next = true
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnButtockAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local idle_name = self:GetAnimName("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,idle_name,true)
    self.trigger_next = true
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnMechanismAnimationDone(track)
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local wait_name = self:GetAnimName("HEAD1-2")
    self.skeleton.AnimationState:SetAnimation(0,wait_name,false)
    --等待。。。。
    local Complete2 = self.skeleton.AnimationState.Complete
    self.delegate = function(track)
        self:OnWaitAnimationDone(track)
    end
    Complete2 = Complete2 + self.delegate
    self.skeleton.AnimationState.Complete = Complete2 
end


function M:OnWaitAnimationDone()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self:PlaySound("se_skin_1001505_guzhang")
    local idle_name = self:GetAnimName("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,idle_name,true)
    self.spineInteractive:SetSkinGameState(false)
    self.elemsBinder.ringNode.gameObject:SetActive(false)
    self.trigger_next = true
end

function M:OnRingAnimationDone(track)
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local idle_name = self:GetAnimName("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,idle_name,true)
    self.trigger_next = true
    self.spineInteractive:SetSkinGameState(false)
    self.spineInteractive:SetInterLevel(nil)
end

function M:StopCountTimer()
    if self.countTimer then
        self.countTimer:Stop()
        self.countTimer = nil
    end
end

function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10015,1001505,0, audio_name, SoundType.RoleAct)
    return len
end

function M:OnDrag(eventData)
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.ringNode.position = worldPos
    elemsBinder.ringIk.position = worldPos
end

function M:OnBeginDrag(eventData)
    if not self.isOnDrag then
        self:StopCountTimer()
    end
    self.isOnDrag = true
end

function M:OnEndDrag(eventData)
    self.isOnDrag = false
    -- --杯子放回原处
    local elemsBinder = self.elemsBinder
    local worldPos = elemsBinder.ringNode.position
    if self.ringTiggerBox:OverlapPoint(worldPos) then
        elemsBinder.ringNode.gameObject:SetActive(false)
        local Complete2 = self.skeleton.AnimationState.Complete
        Complete2 = Complete2 - self.delegate
        self.skeleton.AnimationState.Complete = Complete2 

        local anim_name = self:GetAnimName("HEAD1-3")
        self.delegate = function(track)
            self:OnRingAnimationDone(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        elemsBinder.ringNode.localPosition = self.origin_pos
        elemsBinder.ringIk.localPosition = self.origin_pos
        self:PlaySound("se_skin_1001505_head1_3")
    else

        local dis = Vector3.Distance(elemsBinder.ringNode.localPosition, self.origin_pos)
        local time = math.min(dis / 1000,0.5)
        elemsBinder.ringNode.gameObject:SetActive(true)
        elemsBinder.ringNode:DOLocalMove(self.origin_pos, time)
        elemsBinder.ringIk:DOLocalMove(self.origin_pos,time):OnComplete(function ()
            elemsBinder.ringNode.localPosition = self.origin_pos
            elemsBinder.ringIk.localPosition = self.origin_pos
        end)
    end
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:RemoveEvent() 
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountTimer()
    self:RemoveEvent()
    self:OnUnInitEvent()
    self.spineInteractive:SetSkinGameState(false)
end


return M