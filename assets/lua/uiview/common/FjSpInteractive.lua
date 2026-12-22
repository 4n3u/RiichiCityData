
---@class FjSpInteractive
local M = class()
local _instance = nil
local TIME_OUT = 5
local LERP_SPEED = 5

function M:ctor(go,parent)
    _instance = self
    self.go = go
    self.parent = parent
    self.skeleton = nil
    self.spineInteractive = nil
    self.clothesState = nil
    self.isChangeEnter = nil
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton = self.elemsBinder.skeleton

    --初始化特殊的全屏状态角色
    --[[local full_screen_prefab = self.parent.prefabLoader:Load(EResType.NormalSpine, "full_screen_1003004")
    self.fullScreenPrefabGo = FunctionUtil.newObject(full_screen_prefab, self.parent.uiElemsBinder.roleNode or self.parent.uiElemsBinder.roleImgClick)
    self.fullScreenBidner = CommonHelper.GetUIElemBinder(self.fullScreenPrefabGo)]]
    self.fullScreenBidner = CommonHelper.GetUIElemBinder(self.elemsBinder.fullScreenGo)
    self.fullScreenSkeleton = self.fullScreenBidner.skeleton
   --[[ self.fullScreenSkeleton.AnimationState:SetAnimation(1,"IDLE2",true)
    self.fullScreenBidner.head:SetActive(false)]]

    self:ReSetFullScreenGoPos()
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local state = self.playerModel:GetFjSpSkinState()
    self:SetChangeSkinState(state)
end


function M:OnInitEvent()


    if self.fullScreenBidner then
        UITools.AddSelfClickHandle(self, self.fullScreenBidner.head, self.ChangeSkinBack)
    end
end

function M:ReSetFullScreenGoPos()
    self.elemsBinder.fullScreenGo.transform.parent = self.elemsBinder.go.transform.parent.transform
    self.elemsBinder.fullScreenRect.localScale = Vector3.New(0.54,0.54,1)
    self.elemsBinder.fullScreenRect.anchoredPosition = Vector3.New(-1715,-1277,0)
    self.elemsBinder.fullScreenGo.transform.parent = self.elemsBinder.go.transform
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:ChangeSkinEnter()
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.PlayWithRole(10030,1003004,0, "click_leg_1003004", SoundType.Voice)

    self:ReSetFullScreenGoPos()
    self.elemsBinder.fullScreenGo:SetActive(true)
    --self.elemsBinder.mask:SetActive(true)
    self.spineInteractive:SetSkinGameState(true)
    local track = self.skeleton.AnimationState:GetCurrent(0)
    if track then
        local name = FunctionUtil.GetSpineAnimationName(track.Animation)
        if name == "KAI/IDLE" then
            --self.skeleton.AnimationState:ClearTracks()
            self.skeleton.AnimationState:SetAnimation(0,"KAI/XIZHEN",true)
            self.clothesState = 1
        elseif name == "GUAN/IDLE" then
            --self.skeleton.AnimationState:ClearTracks()
            self.skeleton.AnimationState:SetAnimation(0,"GUAN/XIZHEN",true)
            self.clothesState = 0
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.OnEndAnimationCompleteRole
        self.skeleton.AnimationState.Complete = Complete
    end

    if self.fullScreenSkeleton then
        --self.fullScreenSkeleton.AnimationState:ClearTracks()
        self.fullScreenSkeleton.AnimationState:SetAnimation(0,"HEAD1",false)
        local Complete = self.fullScreenSkeleton.AnimationState.Complete
        Complete = Complete + self.OnEndAnimationComplete
        self.fullScreenSkeleton.AnimationState.Complete = Complete
    end

end

function M:GetChangeSkinState()
    return self.isChangeEnter
end

function M:SetChangeSkinState(isChange)
    if isChange == nil then
        isChange = false
    end
    self.elemsBinder.fullScreenGo:SetActive(isChange)
    if self.isChangeEnter and isChange == false then
        self.spineInteractive:SetSkinGameState(false)
    end
    --self.fullScreenSkeleton.AnimationState:ClearTracks()
    if isChange then
        self.fullScreenSkeleton.AnimationState:SetAnimation(0,"IDLE1",true)
    else
        self.fullScreenSkeleton.AnimationState:SetAnimation(0,"IDLE2",true)
    end
    self.isChangeEnter = isChange
    self.fullScreenBidner.head:SetActive(self.isChangeEnter)
    self.playerModel:SetFjSpSkinState(self.isChangeEnter)
end

function M:ChangeSkinBack(clickGo,isMatching)
    if not self.isChangeEnter then
        return
    end
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.PlayWithRole(10030,1003004,0, "click_full_head_1003004", SoundType.Voice)
   --[[ --有可能特别快的切换
    local track = self.roleSpineSkeleton.AnimationState:GetCurrent(2)
    local name = FunctionUtil.GetSpineAnimationName(track.Animation)
    if track then
        track.AnimationStart = 0.5
        track.TimeScale = 0
    end]]


    self.isChangeEnter = false
    self.fullScreenBidner.head:SetActive(false)
    self.playerModel:SetFjSpSkinState(self.isChangeEnter)
    --原皮也还原
    --self.skeleton.AnimationState:SetAnimation(0,self.clothesState == 1 and "KAI/IDLE" or "GUAN/IDLE",true)

    if self.fullScreenSkeleton then
        if isMatching then
            self.fullScreenSkeleton.AnimationState:SetAnimation(0,"HEAD3",false)
        else
            self.fullScreenSkeleton.AnimationState:SetAnimation(0,"HEAD2",false)
        end
        local Complete = self.fullScreenSkeleton.AnimationState.Complete
        Complete = Complete + self.OnEndAnimationCompleteEnd
        self.fullScreenSkeleton.AnimationState.Complete = Complete
    end
end

function M.OnEndAnimationComplete(trackEntry)
    if trackEntry.TrackIndex ~= 0 then
        return
    end
    local self = _instance
    local self = _instance
    --self.fullScreenSkeleton.AnimationState:ClearTracks()
    self.fullScreenSkeleton.AnimationState:SetAnimation(0,"IDLE1",true)
    local self = _instance
    local Complete = self.fullScreenSkeleton.AnimationState.Complete
    Complete = Complete - self.OnEndAnimationComplete
    self.fullScreenSkeleton.AnimationState.Complete = Complete

    self.isChangeEnter = true
    self.playerModel:SetFjSpSkinState(self.isChangeEnter)
    self.fullScreenBidner.head:SetActive(true)

    --Event.Brocast(InternalEvt.show_skin_click_go,1003004)
end

function M.OnEndAnimationCompleteRole(trackEntry)
    local self = _instance
    self.skeleton.AnimationState:ClearTrack(0)
    self.skeleton.AnimationState:SetAnimation(0,self.clothesState == 1 and "KAI/IDLE" or "GUAN/IDLE",true)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.OnEndAnimationCompleteRole
    self.skeleton.AnimationState.Complete = Complete
    --[[ if self.isChangeEnter == false then
         self.spineInteractive:SetSkinGameState(false)
     end]]
end

function M.OnEndAnimationCompleteEnd(trackEntry)
    if trackEntry.TrackIndex ~= 0 then
        return
    end
    local self = _instance
    --self.fullScreenSkeleton.AnimationState:ClearTracks()
    self.fullScreenSkeleton.AnimationState:SetAnimation(0,"IDLE2",true)
    local Complete = self.fullScreenSkeleton.AnimationState.Complete
    Complete = Complete - self.OnEndAnimationCompleteEnd
    self.fullScreenSkeleton.AnimationState.Complete = Complete

    self.spineInteractive:SetSkinGameState(false)
    --self.elemsBinder.mask:SetActive(false)

    --原皮也还原
    --self.skeleton.AnimationState:SetAnimation(0,self.clothesState == 1 and "KAI/IDLE" or "GUAN/IDLE",true)
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:PlayAnimation(trackIndex, animationName, loop)
    self.skeleton.AnimationState:SetAnimation(trackIndex, animationName, loop)
end

function M:RemoveEvent()
    if self.fullScreenSkeleton then
        local Complete = self.fullScreenSkeleton.AnimationState.Complete
        Complete = Complete - self.OnEndAnimationComplete
        Complete = Complete - self.OnEndAnimationCompleteEnd
        self.fullScreenSkeleton.AnimationState.Complete = Complete
    end

    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.OnEndAnimationCompleteRole
    self.skeleton.AnimationState.Complete = Complete

    self.spineInteractive:SetSkinGameState(false)
end

function M:Destroy()
    self:RemoveEvent()
    self:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self, self.fullScreenPrefabGo)
    FunctionUtil.destroy(self.fullScreenPrefabGo)
    self.fullScreenPrefabGo = nil
end

return M