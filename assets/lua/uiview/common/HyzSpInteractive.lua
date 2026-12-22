local M          = class()
local TimerTable = require "Common/TimerTable"
local WaitTime   = 5
local cache_spine_status_key = "cache_1003606_status"
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor(go,parent)
    self.go               = go
    self.parent           = parent
    self.skeleton         = nil
    self.spineInteractive = nil
    self.delegate         = nil
    self.timerTable       = TimerTable.new()
    self.countTimer       = nil
    self.spine_status     = 1
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    local elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.elemsBinder = elemsBinder
    self.skeleton = elemsBinder.skeleton
    self.texieSkeleton = elemsBinder.texieSkeleton
    local status = self:GetCacheStatus()
    self.spine_status = status
    local anim_name = self:GetAnim("IDLE")
    self.skeleton.AnimationState:SetAnimation(0, anim_name, true)
    if status == 2 then
        self.texieSkeleton.AnimationState:SetAnimation(0, anim_name, true)
    end
    self:EnterStatus(status)
end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.danceBtn,self.OnClickDance)
    UITools.AddSelfClickHandle(self,elemsBinder.chestBtn,self.OnClickChest)
    UITools.AddSelfClickHandle(self,elemsBinder.buttocksBtn,self.OnClickButtocks)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Trigger(body_part)

    local elemsBinder  = self.elemsBinder
    if self.spine_status == 1 then    
        if body_part == EnumDefine.BodyPartType.Chest then
            --点击胸部
            local flag0 = self:GetCurMatchAnimName(0,"IDLE")
            if flag0 then 
                self.delegate = function(track)
                    self:OnChestDone(track)
                end
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete 
                local anim_name = self:GetAnim("HEAD1")
                self:PlaySound("se_skin_1003606_state2_head1")
                self.skeleton.AnimationState:SetAnimation(0, anim_name, false)
                self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            end
        end
    
        if body_part == EnumDefine.BodyPartType.Buttocks then
            --点击臀部
            local flag0 = self:GetCurMatchAnimName(0,"IDLE")
            if flag0 then
                self.delegate = function(track)
                    self:OnButtockDone(track)
                end
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete 
                local anim_name = self:GetAnim("HEAD2")
                self:PlaySound("se_skin_1003606_state2_head2")
                self.skeleton.AnimationState:SetAnimation(0, anim_name, false)
                self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            end
        end
    
        if body_part == EnumDefine.BodyPartType.Head then
            --点击头部
             --转场特效
             local flag0 = self:GetCurMatchAnimName(0,"IDLE")
             if flag0 then
                 elemsBinder.effect_Idle:SetActive(false)
                 elemsBinder.effect_Idle:SetActive(true) 
                 self.timerTable:Append(function ()                   
                     self.spine_status = 2
                     local anim_name = self:GetAnim("IDLE")
                     self:EnterStatus(2)
                     self:CacheStatus(2)
                     self.skeleton.AnimationState:SetAnimation(0, anim_name, true)
                 end,0.43,1)
                 self:PlaySound("se_skin_1003606_state_change")
             end
        end
    else

        if body_part == EnumDefine.BodyPartType.Expand then
            --点击机器人头部 出现 
            local flag0 = self:GetCurMatchAnimName(0,"IDLE")
            local flag1 = self:GetCurMatchAnimName(0,"IDLE1")
            local flag2 = self:GetCurMatchAnimName(0,"IDLE2")
            if flag0 and (not flag1) and (not flag2) then
                local anim_name = self:GetAnim("QIEHUAN-ANNIU1")
                self.delegate = function(track)
                    self:OnQieHuanAA1(track)
                end
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete 
                --融合播放 QIEHUAN-ANNIU1 接着播放 QIEHUAN-ANNIU2
                self.texieSkeleton.AnimationState:SetEmptyAnimation(1,0)
                self.skeleton.AnimationState:SetAnimation(1,anim_name,false)
                self.texieSkeleton.AnimationState:SetAnimation(1,anim_name,false)
                self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                self:PlaySound("se_skin_1003606_state1_qiehuan_anniu1")

                --UI退场
                if not UIHelper.IsViewShow(UIViewDef.Matching) then
                    local hallView = UIHelper.FindView(UIViewDef.Hall)
                    if hallView then
                        hallView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalOut",0)
                    end
                    
                    self.timerTable:Append(function ()
                        if hallView then
                            if hallView.uiElemsBinder.childViewRootTrans then
                                hallView.uiElemsBinder.childViewRootTrans.gameObject:SetActive(false)
                            end
                        end
                    end,0.5,1)
                end
            elseif flag1 then
                local anim_name = self:GetAnim("QIEHUAN-ANNIU3")
                self.delegate = function(track)
                    self:OnQieHuanAA3(track)
                end
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete 
                self.texieSkeleton.AnimationState:SetEmptyAnimation(1,0)
                self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
                self.texieSkeleton.AnimationState:SetAnimation(0,anim_name,false)
                self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)

                if not UIHelper.IsViewShow(UIViewDef.Matching) then
                    local hallView = UIHelper.FindView(UIViewDef.Hall)
                    if hallView then
                        hallView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalIn",0)
                        if hallView.uiElemsBinder.childViewRootTrans then
                            hallView.uiElemsBinder.childViewRootTrans.gameObject:SetActive(true)
                        end
                    end
                end
            end
        end

        if body_part == EnumDefine.BodyPartType.Expand2 then
            --点击角色头部
            --播放转场
            local flag0 = self:GetCurMatchAnimName(0,"IDLE")
            local flag1 = self:GetCurMatchAnimName(0,"IDLE1")
            local flag2 = self:GetCurMatchAnimName(0,"IDLE2")
            if flag0 and (not flag1) and (not flag2) then
                elemsBinder.effect_Idle:SetActive(false)
                elemsBinder.effect_Idle:SetActive(true)
                self.timerTable:Append(function ()
                    self:EnterStatus(1)
                    self.spine_status = 1
                    self:CacheStatus(1)
                    local anim_name = self:GetAnim("IDLE")
                    self.skeleton.AnimationState:SetEmptyAnimation(1,0)
                    self.texieSkeleton.AnimationState:SetEmptyAnimation(1,0)
                    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
                    self.texieSkeleton.AnimationState:SetEmptyAnimation(0,0)
                end,0.43,1)
                self:PlaySound("se_skin_1003606_state_change")
            end
        end
    end
end

function M:OnClickDance()
    --是否正在播放动画呢？
    if self.spineInteractive.cur_inter_level ~= nil then
        return
    end
    local flag1 = self:GetCurMatchAnimName(0,"IDLE1")
    local flag2 = self:GetCurMatchAnimName(0,"IDLE2")
    if flag1 or flag2 then 
        local anim_name = self:GetAnim("QIEHUAN-HEAD1")
        self.delegate = function(track)
            self:OnQieHuanHead1(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(1,anim_name,false)
        self.texieSkeleton.AnimationState:SetAnimation(1,anim_name,false)
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self:PlaySound("se_skin_1003606_state1_qiehuan_head1")
    end
end

function M:OnClickChest()

    --是否正在播放动画呢？
    if self.spineInteractive.cur_inter_level ~= nil then
        return
    end
    local flag1 = self:GetCurMatchAnimName(0,"IDLE1")
    if flag1 then    
        local anim_name = self:GetAnim("QIEHUAN-HEAD2")
        self.delegate = function(track)
            self:OnQieHuanHead2(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(1,anim_name,false)

        self.texieSkeleton.AnimationState:SetAnimation(1,anim_name,false)
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action) 
    end
end

function M:OnClickButtocks()
    --是否正在播放动画呢？
    if self.spineInteractive.cur_inter_level ~= nil then
        return
    end
    local flag1 = self:GetCurMatchAnimName(0,"IDLE1")
    local flag2 = self:GetCurMatchAnimName(0,"IDLE2")
    if flag1 or flag2 then
        local elemsBinder = self.elemsBinder
        local anim_name = self:GetAnim("QIEHUAN-HEAD3")
        self.delegate = function(track)
            self:OnQieHuanHead3(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(1,anim_name,false)
        self.texieSkeleton.AnimationState:SetAnimation(1,anim_name,false)
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        elemsBinder.effect_Qiehuan_Head3:SetActive(false)
        elemsBinder.effect_Qiehuan_Head3:SetActive(true)
        self.timerTable:Append(function ()
           elemsBinder.effect_Qiehuan_Head3:SetActive(false)
        end,1,1)
        self:PlaySound("se_skin_1003606_state1_qiehuan_head3")
    end
end

function M:OnQieHuanHead3(track)
    if track.TrackIndex ~= 1 then
        return
    end

    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 

    local anim_name = self:GetAnim("HEAD2")
    self.delegate = function(track)
        self:OnAsHead2(track)
    end
     self.texieSkeleton.AnimationState:SetEmptyAnimation(1,0)
    local Complete2 = self.skeleton.AnimationState.Complete
    Complete2 = Complete2 + self.delegate
    self.skeleton.AnimationState.Complete = Complete2 
    self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
    self.texieSkeleton.AnimationState:SetAnimation(0,anim_name,false)
    self:PlaySound("se_skin_1003606_state1_head2")
end


function M:OnQieHuanHead2(track)
    if track.TrackIndex ~= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetEmptyAnimation(1,0)
    -- self.texieSkeleton.AnimationState:SetEmptyAnimation(1,0)
    local anim_name = self:GetAnim("IDLE2")
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.texieSkeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnQieHuanHead1(track)
    if track.TrackIndex ~= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local anim_name = self:GetAnim("HEAD1")
    self.delegate = function(track)
        self:OnAsHead1(track)
    end
    self.skeleton.AnimationState:SetEmptyAnimation(1,0)
    log("---")
    self.texieSkeleton.AnimationState:SetEmptyAnimation(1,0)
    local Complete2 = self.skeleton.AnimationState.Complete
    Complete2 = Complete2 + self.delegate
    self.skeleton.AnimationState.Complete = Complete2 
    self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
    self.texieSkeleton.AnimationState:SetAnimation(0,anim_name,false)
    self:PlaySound("se_skin_1003606_state1_head1")
end

function M:OnAsHead1(track)
    if track.TrackIndex ~= 0 then
        return
    end

    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetEmptyAnimation(1,0)
    self.texieSkeleton.AnimationState:SetEmptyAnimation(1,0)
    local anim_name = self:GetAnim("IDLE1")
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.texieSkeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.spineInteractive:SetInterLevel(nil)
    
end

function M:OnAsHead2(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local anim_name = self:GetAnim("IDLE1")
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
    log("the")
    log("the anim_name %s",anim_name)
    self.texieSkeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnQieHuanAA1(track)
    if track.TrackIndex ~= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetEmptyAnimation(1,0)
    -- self.texieSkeleton.AnimationState:SetEmptyAnimation(1,0)
    --播放QIEHUAN-ANNIU2
    local anim_name = self:GetAnim("QIEHUAN-ANNIU2")
    self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
    self.texieSkeleton.AnimationState:SetAnimation(0,anim_name,false)
    self.delegate = function(track)
        self:OnQieHuanAA2(track)
    end
    local Complete2 = self.skeleton.AnimationState.Complete
    Complete2 = Complete2 + self.delegate
    self.skeleton.AnimationState.Complete = Complete2
end

function M:OnQieHuanAA2(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local anim_name = self:GetAnim("IDLE1")
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.texieSkeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnQieHuanAA3(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local anim_name = self:GetAnim("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.texieSkeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.spineInteractive:SetInterLevel(nil)
    log("----------")
end

function M:OnChestDone(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local anim_name = self:GetAnim("IDLE")
    self.skeleton.AnimationState:SetAnimation(0, anim_name, true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnButtockDone(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    local anim_name = self:GetAnim("IDLE")
    self.skeleton.AnimationState:SetAnimation(0, anim_name, true)
    self.spineInteractive:SetInterLevel(nil)
end


function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:GetAnim(anim_name)
    if self.spine_status == 1 then
        return string.format("zhuangtai2/%s",anim_name)
    else
        return string.format("zhuangtai1/%s",anim_name)
    end
end

function M:EnterStatus(idx)
    local elemsBinder = self.elemsBinder

    if idx == 1 then
        elemsBinder.expand.transform.localScale = cache_vec3:Set(0,0,0)
        elemsBinder.expand2.transform.localScale = cache_vec3:Set(0,0,0)
        elemsBinder.danceBtn:SetActive(false)
        elemsBinder.chestBtn:SetActive(false)
        elemsBinder.buttocksBtn:SetActive(false)
        elemsBinder.buttocks.transform.localScale = cache_vec3:Set(1,1,1)
        elemsBinder.head.transform.localScale = cache_vec3:Set(1,1,1)
        elemsBinder.chest.transform.localScale = cache_vec3:Set(1,1,1)
    elseif idx == 2 then

        elemsBinder.expand.transform.localScale = cache_vec3:Set(1,1,1)
        elemsBinder.expand2.transform.localScale = cache_vec3:Set(1,1,1)
        elemsBinder.danceBtn:SetActive(true)
        elemsBinder.chestBtn:SetActive(true)
        elemsBinder.buttocksBtn:SetActive(true)
        elemsBinder.buttocks.transform.localScale = cache_vec3:Set(0,0,0)
        elemsBinder.head.transform.localScale = cache_vec3:Set(0,0,0)
        elemsBinder.chest.transform.localScale = cache_vec3:Set(0,0,0)
    end
end

function M:GetCurMatchAnimName(idx,anim_name)
    local track = self.skeleton.AnimationState:GetCurrent(idx)
    if track then
        local name = FunctionUtil.GetSpineAnimationName(track.Animation)
        local startPos, endPos = string.find(name, anim_name)
        if startPos then
            return true
        else
            return false
        end
    end
    return false
end

function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10036,1003606,0, audio_name, SoundType.RoleAct)
    return len
end


function M:CacheStatus(idx)
     csharp.PlayerPrefs.SetInt(cache_spine_status_key, idx)
end

function M:GetCacheStatus()
    local idx = csharp.PlayerPrefs.GetInt(cache_spine_status_key, 1)
    return idx
end

function M:RemoveEvent() 
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
end

function M:Destroy()
    self:RemoveEvent()
    self:OnUnInitEvent()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.spineInteractive:SetSkinGameState(false)
end


return M