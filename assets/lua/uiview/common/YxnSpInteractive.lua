
local M          = class()
local TimerTable = require "Common/TimerTable"

InternalEvt.on_yxnsp_spine_trigger = "on_yxnsp_spine_trigger"

local ROLE_ID  = 10067
local SKIN_ID  = 1006702
local YOUYIZI  = "youyizi" --有椅子
local WUYIZI   = "wuyizi"  --无椅子
local YOUYIZI_IDLE  = "youyizi/IDLE" --有椅子
local WUYIZI_IDLE   = "wuyizi/IDLE"  --无椅子

function M:ctor(go,parent,preivew)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = CommonHelper.GetUIElemBinder(go)
    self.skeleton         = nil
    self.delegate         = nil
    self.preivew          = preivew
    self.in_game          = false
    self.is_cover         = false
    self.is_pull          = false
    self.timerTable       = nil
    self.count_timer      = nil
    self.touch_count      = 0
    ---@type InteractiveModel
    self.interactiveModel = GameModules.ModelMgr:GetModel(EModelType.InteractiveModel)
    self.user_id          = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()

    self.skeleton = self.elemsBinder.skeleton
    self.timerTable = TimerTable.new()
    self:SetClickRootState(false)
end

function M:OnInitEvent()

end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--是否为无椅子状态，默认有椅子
function M:IsWuYiZi()
    local cache_info = self.interactiveModel:GetCacheInfo(self.user_id,ROLE_ID,SKIN_ID,0,"skeleton")
    return cache_info ~= nil and cache_info.idle_anim == WUYIZI_IDLE
end

--当前所在的文件夹(youyizi/wuyizi)
function M:GetChairFolder()
    if self:IsWuYiZi() then
        return WUYIZI
    end
    return YOUYIZI
end

--根据当前youyizi/wuyizi缓存状态，转换成真实动画名
function M:GetRealAnimationName(name)
    return self:GetChairFolder().."/"..name
end

function M:Trigger(body_part,part_configs)
    if self.isPlaying then
        return
    end

    if not self.in_game then
        if body_part == EnumDefine.BodyPartType.Other then
            self.spineInteractive:PlayByBodyPart(body_part,part_configs)
            return
        end

        if body_part == EnumDefine.BodyPartType.Head then
            --点击Head，在youyizi和wuyizi之间切换，隐藏/显示椅子，只能在普通状态下切换
            self:OnClickHead()
            return
        end

        if body_part == EnumDefine.BodyPartType.Buttocks then
            --点击Buttocks，纯动画 IDLE->click1->IDLE
            self.delegate = function(track)
                self:OnChangeIdleAnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,self:GetRealAnimationName("click1"),false)
            self:AddDelegate()
            self:PlaySound("se_skin_1006702_click_1")
            self.isPlaying = true
        end

        if body_part == EnumDefine.BodyPartType.Chest then
            --点击Chest，纯动画 IDLE->click2->IDLE
            self.delegate = function(track)
                self:OnChangeIdleAnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,self:GetRealAnimationName("click2"),false)
            self:AddDelegate()
            self:PlaySound("se_skin_1006702_click_2")
            self.isPlaying = true
        end

        if body_part == EnumDefine.BodyPartType.Expand then
            --点击Expand，插播交互，进入click3_idle状态 IDLE->click3_AqieB->click3_idle
            self.delegate = function(track)
                self:OnChangeClick3IdleAnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,self:GetRealAnimationName("click3_AqieB"),false)
            self:AddDelegate()
            self:PlaySound("se_skin_1006702_click_qiehuan")
            self.in_game = true
            self.isPlaying = true
        end
    else
        if body_part == EnumDefine.BodyPartType.Other then
            self.spineInteractive:PlayByBodyPart(body_part,part_configs)
            return
        end

        if body_part == EnumDefine.BodyPartType.Expand2 then
            --点击Expand2 click3_idle->click3_molian->click3_idle
            self.delegate = function(track)
                self:OnChangeClick3IdleAnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,self:GetRealAnimationName("click3_molian"),false)
            self:AddDelegate()
            self:PlaySound("se_skin_1006702_click_3_molian")
            self.isPlaying = true
        end

        if body_part == EnumDefine.BodyPartType.Expand3 then
            --点击Expand3 click3_idle->click3_moxiong->click3_idle
            self.delegate = function(track)
                self:OnChangeClick3IdleAnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,self:GetRealAnimationName("click3_moxiong"),false)
            self:AddDelegate()
            self:PlaySound("se_skin_1006702_click_3_moxiong")
            self.isPlaying = true
        end

        if body_part == EnumDefine.BodyPartType.Expand4 then
            --点击Expand4，连续点击3次，前两次回到click3_idle，第三次退出回到IDLE
            self.touch_count = self.touch_count + 1
            if self.touch_count >= 3 then
                self.delegate = function(track)
                    self:OnChangeIdleAnimationDone(track)
                end
                self.skeleton.AnimationState:SetAnimation(0,self:GetRealAnimationName("click3_kubu_motui3"),false)
                self:AddDelegate()
                self:PlaySound("se_skin_1006702_click_3_kuabu3")
                self.isPlaying = true
            else
                local anim_name = self.touch_count == 1 and "click3_kubu_motui" or "click3_kubu_motui2"
                local sound_name = self.touch_count == 1 and "se_skin_1006702_click_3_kuabu1" or "se_skin_1006702_click_3_kuabu2"
                self.delegate = function(track)
                    self:OnChangeClick3IdleAnimationDone(track)
                end
                self.skeleton.AnimationState:SetAnimation(0,self:GetRealAnimationName(anim_name),false)
                self:AddDelegate()
                self:PlaySound(sound_name)
                self.isPlaying = true
            end
        end
    end
end

--点击头部，切换youyizi/wuyizi缓存状态，并刷新为对应文件夹下的当前待机动画
function M:OnClickHead()
    local newFolder = self:IsWuYiZi() and YOUYIZI or WUYIZI
    local cacaheName = self:IsWuYiZi() and YOUYIZI_IDLE or WUYIZI_IDLE
    self.interactiveModel:SetCacheInfo(self.user_id,ROLE_ID,SKIN_ID,0,"skeleton",cacaheName)
    local idleName = self.in_game and "click3_idle" or "IDLE"
    self.skeleton.AnimationState:SetAnimation(0,newFolder.."/"..idleName,true)
    --self:PlaySound("se_skin_1006702_head")
end

function M:OnChangeIdleAnimationDone(track)
    self:DeleteDelegate()
    self.skeleton.AnimationState:SetAnimation(0,self:GetRealAnimationName("IDLE"),true)
    self.delegate = nil
    self.isPlaying = false
    self.in_game = false
    self.touch_count = 0
    self:SetClickRootState(false)
end

function M:OnChangeClick3IdleAnimationDone(track)
    self:DeleteDelegate()
    self.skeleton.AnimationState:SetAnimation(0,self:GetRealAnimationName("click3_idle"),true)
    self.delegate = nil
    self.isPlaying = false
    self:SetClickRootState(true)
end

--切换普通/特殊点击区域，isSpecial为true时激活specialClickRoot，否则激活normalClickRoot
function M:SetClickRootState(isSpecial)
    if self.elemsBinder.normalClickRoot then
        self.elemsBinder.normalClickRoot:SetActive(not isSpecial)
    end
    if self.elemsBinder.specialClickRoot then
        self.elemsBinder.specialClickRoot:SetActive(isSpecial)
    end
end

function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(ROLE_ID,SKIN_ID,0, audio_name, SoundType.RoleAct)
    return len
end

function M:StopCountDownTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:AddDelegate()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete + self.delegate
    self.skeleton.AnimationState.Complete = Complete
end

function M:DeleteDelegate()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
end

function M:RemoveEvent()
    if self.delegate then
        self:DeleteDelegate()
    end
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()
    self:RemoveEvent()
    self:OnUnInitEvent()
    self.spineInteractive:SetSkinGameState(false)
end


return M
