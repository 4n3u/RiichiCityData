
local M          = class()
local TimerTable = require "Common/TimerTable"
local MaxWaitTime = 5
function M:ctor(go,parent,preivew)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = CommonHelper.GetUIElemBinder(go)
    self.skeleton         = nil
    self.delegate         = nil
    self.preivew          = preivew
    self.timerTable       = nil
    self.show_dolphin     = false
    self.show_weiba       = false
    self.isOnDrag         = false
    self.uiCamera         = nil
    self.is_trigger_game  = false
    self.roleLeft         = nil
    self.roleRight        = nil
    self.origin_pos       = nil
    self.count_timer      = nil
    self.to_parent        = false
    self.origin_wp_list   = {}
    self.origin_sc_list   = {}
    self.origin_parent    = nil
    self.displayParent    = nil
    self.texieSkeleton    = nil
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    local elemsBinder = self.elemsBinder
    self.skeleton = self.elemsBinder.skeleton
    self.timerTable = TimerTable.new()
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.roleLeft = elemsBinder.roleLeft
    self.roleRight = elemsBinder.roleRight
    self.origin_pos = elemsBinder.gunNode.localPosition
    
    for k,v in pairs(elemsBinder.eff_rtfs or {}) do
        local name = v.name
        local pos = v.position
        local scale = v.lossyScale
        self.origin_wp_list[name] = pos
        self.origin_sc_list[name] = scale
    end
    
    self.origin_parent = self.go.transform.parent
    elemsBinder.tx_rtf.gameObject:SetActive(true)
    self.texieSkeleton = elemsBinder.dispaly
    elemsBinder.tx_rtf.gameObject:SetActive(false)
    self.texieSkeleton.color = Color.New(1,1,1,1)

    local show_weiba = csharp.PlayerPrefs.GetInt(PrefsKey.sz_sp_idle_weiba_state, 0) == 1
    local show_haitun = csharp.PlayerPrefs.GetInt(PrefsKey.sz_sp_idle_haitun_state, 0) == 1

    if show_weiba then
        self.skeleton.AnimationState:SetAnimation(2,"weiba",true)
        self.show_weiba = true
    end

    if show_haitun then
        self.skeleton.AnimationState:SetAnimation(1,"jingyv",true)
        self.show_dolphin = true
    end
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:SetDisplayParent(parent)
    self.displayParent = parent
end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfOnDrag(self, elemsBinder.gunNode.gameObject, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)

    elemsBinder.eventTrigger.luaFunc = function(event_idx)
        if event_idx == 1 then
            local aim_name = "texie-baizi"
            if self.show_weiba then
                aim_name = "texie-baizi1"
            end
            self.texieSkeleton.AnimationState:SetAnimation(0,aim_name,false)
            self:SetParent(true)
        elseif event_idx == 2 then
            local aim_name = "texie-heizi"
            if self.show_weiba then
                aim_name = "texie-heizi1"
            end
            self.texieSkeleton.AnimationState:SetAnimation(0,aim_name,false)
            self:SetParent(true)
        elseif event_idx == 3 then
            self:SetParent(false)
        end
    end
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Trigger(body_part)
    local elemsBinder = self.elemsBinder
    log("body part is %s",body_part)
    if body_part == EnumDefine.BodyPartType.Head then
        local anim_name = "HEAD1"
        local Complete = self.skeleton.AnimationState.Complete
        self.delegate = function(trarck)
            self:OnAnimationHeadComplete(trarck)
        end
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self:PlaySound("se_skin_1004104_head1")
        return
    end

    if body_part == EnumDefine.BodyPartType.Expand then

         --显示海豚
         local anim_name = "HEAD2"
         local Complete = self.skeleton.AnimationState.Complete
         self.skeleton.AnimationState:SetAnimation(0,anim_name,false)

         self.delegate = function(trarck)
             self:OnAnimationDolphinShowComplete(trarck)
         end

         if not self.show_dolphin then
            self.skeleton.AnimationState:SetAnimation(1,"jingyv",true)
            self.show_dolphin = true
            csharp.PlayerPrefs.SetInt(PrefsKey.sz_sp_idle_haitun_state, 1)
         end

         Complete = Complete + self.delegate
         self.skeleton.AnimationState.Complete = Complete
         self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
         self:PlaySound("se_skin_1004104_head2")
    end

    if body_part == EnumDefine.BodyPartType.Foot then

        --显示或者隐藏海豚
        if self.show_dolphin then
            self.skeleton.AnimationState:SetEmptyAnimation(1,0)
            self.show_dolphin = false
            csharp.PlayerPrefs.SetInt(PrefsKey.sz_sp_idle_haitun_state, 0)
        else
            self.skeleton.AnimationState:SetAnimation(1,"jingyv",true)
            self.show_dolphin = true
            csharp.PlayerPrefs.SetInt(PrefsKey.sz_sp_idle_haitun_state, 1)
        end
    end


    if body_part == EnumDefine.BodyPartType.Ext1 then
        --出现水枪
        local anim_name = "shuiqiang"
        local Complete = self.skeleton.AnimationState.Complete
        self.skeleton.AnimationState:SetAnimation(3,anim_name,false)
        self.delegate = function(trarck)
            self:OnAnimationShootComplete(trarck)
        end
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete
        self.spineInteractive:SetSkinGameState(true)
        self:PlaySound("")
    end

    if body_part == EnumDefine.BodyPartType.Ext2 then
        --妖形态
        self:InitEffPos()
        if self.show_weiba then
            self.skeleton.AnimationState:SetEmptyAnimation(2,0)
            self.show_weiba = false
            elemsBinder.animator:Play("")
            elemsBinder.animator:Play("qiehuan_weiba")
            self:PlaySound("se_skin_1004104_weiba")
            csharp.PlayerPrefs.SetInt(PrefsKey.sz_sp_idle_weiba_state, 0)
        else
            local anim_name = "weiba"
            self.skeleton.AnimationState:SetAnimation(2,anim_name,true)
            self.show_weiba = true
            elemsBinder.animator:Play("")
            elemsBinder.animator:Play("qiehuan_weiba")
            self:PlaySound("se_skin_1004104_weiba")
            csharp.PlayerPrefs.SetInt(PrefsKey.sz_sp_idle_weiba_state, 1)
        end
      
    end
end

function M:OnDrag(eventData)
    if not self.is_trigger_game then
        return
    end
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.gunNode.position = worldPos
    elemsBinder.gunIk.position = worldPos
end

function M:OnBeginDrag(eventData)
    if not self.is_trigger_game then
        return
    end
    if not self.isOnDrag then
        self.isOnDrag = true
    end
    self:StopCountDownTimer()
end

function M:OnEndDrag(eventData)

    if not self.is_trigger_game then
        return
    end
    self.isOnDrag = false
    local elemsBinder = self.elemsBinder
    local worldPos = elemsBinder.gunNode.position

    self.spineInteractive:SetSkinGameState(true)
    if self.roleLeft:OverlapPoint(worldPos) then

        --先移动到pop parent 
        -- self:SetParent(true)

        --先保证移除事件
        self.skeleton.AnimationState:SetEmptyAnimation(3,0)
        local Complete2 = self.skeleton.AnimationState.Complete
        Complete2 = Complete2 - self.delegate
        self.skeleton.AnimationState.Complete = Complete2
        self:StopCountDownTimer()
        self.delegate = function(track)
            self:OnRoleBzAnimationDone(track)
        end
        --绑定新事件
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,"texie-baizi",false)
        elemsBinder.gunNode.localPosition = self.origin_pos
        elemsBinder.gunIk.localPosition = self.origin_pos
        elemsBinder.gunNode.gameObject:SetActive(false)
        self:InitEffPos()
        elemsBinder.animator:Play("")
        elemsBinder.animator:Play("texie_baizi")
        self:PlaySound("se_skin_1004104_texie_baizi")
        return
    end

    if self.roleRight:OverlapPoint(worldPos) then

        --先移动到pop parent 
        -- self:SetParent(true)

        --先保证移除事件
        self.skeleton.AnimationState:SetEmptyAnimation(3,0)
        local Complete2 = self.skeleton.AnimationState.Complete
        Complete2 = Complete2 - self.delegate
        self.skeleton.AnimationState.Complete = Complete2
        self:StopCountDownTimer()
        self.delegate = function(track)
            self:OnRoleHzAnimationDone(track)
        end
        --绑定新事件
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,"texie-heizi",false)
        elemsBinder.gunNode.localPosition = self.origin_pos
        elemsBinder.gunIk.localPosition = self.origin_pos
        elemsBinder.gunNode.gameObject:SetActive(false)
        self:InitEffPos()
        elemsBinder.animator:Play("")
        elemsBinder.animator:Play("texie_heizi")
        self:PlaySound("se_skin_1004104_texie_heizi")
        return
    end

    self:StartWaitToIdle()
end

function M:OnRoleBzAnimationDone(track)
    local trackIdx = track.TrackIndex 
    if trackIdx > 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    local name = "IDLE"
    self.skeleton.AnimationState:SetAnimation(0,name,true)
    self.is_trigger_game = false
end

function M:OnTeXieDone(track)
    local Complete = self.display.AnimationState.Complete
    Complete = Complete - self.delegate2
    self.display.AnimationState.Complete = Complete
end

function M:OnRoleHzAnimationDone(track)
    local trackIdx = track.TrackIndex 
    if trackIdx > 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    local name = "IDLE"
    self.skeleton.AnimationState:SetAnimation(0,name,true)
    self.is_trigger_game = false
end

function M:OnAnimationHeadComplete(track)
    local trackIdx = track.TrackIndex 
    if trackIdx > 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    local name = "IDLE"
    self.skeleton.AnimationState:SetAnimation(0,name,true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnAnimationShootComplete(track)
    local elemsBinder = self.elemsBinder
    local trackIdx = track.TrackIndex 
    if trackIdx ~= 3 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.is_trigger_game = true
    elemsBinder.gunNode.gameObject:SetActive(true)
    self:StartWaitToIdle()
end


function M:OnAnimationDolphinShowComplete(track)
    local trackIdx = track.TrackIndex 
    if trackIdx > 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    local name = "IDLE"
    self.skeleton.AnimationState:SetAnimation(0,name,true)

    self.spineInteractive:SetInterLevel(nil)
end

function M:InitEffPos()
    local elemsBinder = self.elemsBinder    
    for k,v in pairs(elemsBinder.eff_rtfs or {}) do
        local name = v.name
        local parentTf = v.parent
        local parent_world_scale = parentTf.lossyScale
        v.position = self.origin_wp_list[name]
        local ori_scale = self.origin_sc_list[name]
        local newScale = Vector3.New(ori_scale.x / parent_world_scale.x,ori_scale.y / parent_world_scale.y,ori_scale.z / parent_world_scale.z)
        v.localScale = newScale
    end
end


function M:SetParent(flag)
    local hallView = UIHelper.FindView(UIViewDef.Hall)
    if flag then
        hallView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalOut",0,1)
        -- self.go.transform.parent = self.displayParent
    else
        hallView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalIn",0,1)
        -- self.go.transform.parent = self.origin_parent
        self.spineInteractive:SetSkinGameState(false)
    end
end

function M:PlaySound(sound_name)
    if sound_name == "" then
        return
    end
    local len = SoundManager.PlayWithRole(10041,1004104,0, sound_name, SoundType.RoleAct)
    return len
end

function M:StartWaitToIdle()
    local elemsBinder = self.elemsBinder
    self:StopCountDownTimer()
    self.count_timer = self.timerTable:Append(function ()
        elemsBinder.gunNode.gameObject:SetActive(false)
        self.is_trigger_game = false
        self.spineInteractive:SetSkinGameState(false)
        self.skeleton.AnimationState:SetEmptyAnimation(3,0)
        elemsBinder.gunNode.localPosition = self.origin_pos
        elemsBinder.gunIk.localPosition = self.origin_pos
    end,MaxWaitTime,1)
end

function M:StopCountDownTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.is_trigger_game = false
    self:StopCountDownTimer()
    self:OnUnInitEvent()
    self.spineInteractive:SetSkinGameState(false)
end


return M
