local TimerTable = require "Common/TimerTable"
local M = class()

--[[---@class BuPoURSpineInteractive
local _instance = nil]]

function M:ctor(go,parent)
    --_instance = self
    self.go = go
    self.spineBinder = CommonHelper.GetUIElemBinder(go)
    self.roleSpineSkeleton = self.spineBinder.skeleton
    self.parent = parent
    self.skeleton = nil
    self.spineInteractive = nil
    self.isPlayingGame = false
    self.timerTable = TimerTable.new()
    self.levelTable = TimerTable.new()
    self.origin_local_pos = nil
    self.origin_local_scale = nil

    self:OnInitEvent()

    self.delegates = {
        ["ChangeToIDLE2"] =  function(trarck)
            self:ChangeToIDLE2(trarck) end,
        ["ChangeToIDLE1"] =  function(trarck)
            self:ChangeToIDLE1(trarck) end,
        ["ChangeToIDLE3"] =  function(trarck)
            self:ChangeToIDLE3(trarck) end,
    }
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:SetSpineGo(go)
    self.go = go
    self.spineBinder = CommonHelper.GetUIElemBinder(go)
    self.roleSpineSkeleton = self.spineBinder.skeleton
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.bupoUrSkinChange, self.OnBupoUrSkinChange)
    Event.AddSelfListener(self, InternalEvt.bupoUrGameEnter, self.OnBupoUrGameEenter)
    Event.AddSelfListener(self, InternalEvt.bupoUrGameExit, self.OnBupoUrGameExit)
    Event.AddSelfListener(self, InternalEvt.bupoUrChanDou, self.OnBupoUrChanDou)
end


--不破颤抖
function M:OnBupoUrChanDou()
    self.roleSpineSkeleton.AnimationState:SetAnimation(2,"YOUXI/CHANDOU", false)
end

function M:OnBupoUrSkinChange(level,step,isPass)
    self.roleSpineSkeleton.AnimationState:ClearTrack(1)
    --self.roleSpineSkeleton.AnimationState:ClearTrack(2)
    local animationName = string.format("YOUXI/ZHOUWEN%s-%s",level,step)
    self.roleSpineSkeleton.AnimationState:SetAnimation(1,animationName, false)
    local fuwenFxGo = self.spineBinder.fX_FuWen_list[level]
    self:PalyEffect({fuwenFxGo},0.6)
    if isPass then
        self.levelTable:Append(function()
            --self.roleSpineSkeleton.AnimationState:ClearTracks()
            local passAnimationName = string.format("YOUXI/TONGGUAN%s",level)
            local len = FunctionUtil.GetSpineAnimationDuration2(self.roleSpineSkeleton.AnimationState,passAnimationName)
            if level == 4 then
                Event.Brocast(InternalEvt.bupoUrGameHide)
                self.roleSpineSkeleton.AnimationState:ClearTracks()
                self.roleSpineSkeleton.AnimationState:SetAnimation(3,passAnimationName, false)
                local Complete = self.roleSpineSkeleton.AnimationState.Complete
                Complete = Complete + self.delegates["ChangeToIDLE2"]
                self.roleSpineSkeleton.AnimationState.Complete = Complete
                self:PalyEffect({self.spineBinder.fX_TongGuan},6)
            else
                self.roleSpineSkeleton.AnimationState:ClearTrack(1)
                self.roleSpineSkeleton.AnimationState:ClearTrack(2)
                self.roleSpineSkeleton.AnimationState:ClearTrack(3)
                self.roleSpineSkeleton.AnimationState:SetAnimation(3,passAnimationName, false)
                local Complete = self.roleSpineSkeleton.AnimationState.Complete
                Complete = Complete + self.delegates["ChangeToIDLE1"]
                self.roleSpineSkeleton.AnimationState.Complete = Complete
                self.levelTable:Append(function()
                    Event.Brocast(InternalEvt.bupoUrNextLevel)
                end,len,1)
            end
        end,0.6)
    end
end

function M:OnBupoUrGameEenter()
    self.origin_local_pos = self.go.transform.localPosition
    self.origin_local_scale = self.go.transform.localScale
    if self.origin_local_pos.x == 125 and self.origin_local_pos.y == -62 and (self.origin_local_scale.x >= 0.4 and self.origin_local_scale.x <= 0.4001 ) and (self.origin_local_scale.y >= 0.4 and self.origin_local_scale.y <= 0.4001) then
        self.normalPosEnter = true
        local newPos = Vector3.New(35,-62,0)
        self.go.transform:DOLocalMove(newPos,0.5)
    else
        self.go.transform.localPosition = Vector3.New(35,-62,0)
        self.go.transform.localScale = Vector3.New(0.4,0.4,1)
    end
end

function M:OnBupoUrGameExit()
    SoundManager.Play(PrefsKey.bupour_game_exit, SoundType.UI)
    --暂停所有有可能的动画
    if self.levelTable then
        self.levelTable:Clear()
    end
    Event.Brocast(InternalEvt.bupoUrGameHide)
    self.roleSpineSkeleton.AnimationState:ClearTracks()
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    --[[self.roleSpineSkeleton.AnimationState:SetAnimation(0,"1/IDLE", true)
    self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton)
    self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()]]
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"YOUXI/IDLE2", false)
    self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()
    self.timerTable:Append(function()
        self.roleSpineSkeleton.AnimationState:ClearTracks()
        self.roleSpineSkeleton.AnimationState:SetAnimation(0,"YOUXI/SHIBAI", false)
        local Complete = self.roleSpineSkeleton.AnimationState.Complete
        Complete = Complete + self.delegates["ChangeToIDLE3"]
        self.roleSpineSkeleton.AnimationState.Complete = Complete
    end,0.1,1)
    --self.roleSpineSkeleton.AnimationState:SetAnimation(0,"1/IDLE", true)
end

function M:PalyEffect(effectGos,effectTime,isChangeState)
    --播放结算状态变化特效
    self:HideActiveEffGo()
    local effTime = effectTime
    self.activeEffGo = effectGos
    self:ActiveEffGo()
    if isChangeState then
        Event.Brocast(InternalEvt.bupoUrGameHide)
    end
    self.timerTable:Append(function()
        self:HideActiveEffGo()
        --[[if isChangeState then
            self:UrSkinChangeState()
        end]]
    end,effTime,1)
end


function M:ChangeToIDLE1(track)
    --self.roleSpineSkeleton.AnimationState:ClearTracks()
    self.roleSpineSkeleton.AnimationState:ClearTrack(1)
    self.roleSpineSkeleton.AnimationState:ClearTrack(2)
    --self.roleSpineSkeleton.AnimationState:ClearTrack(3)
    --self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    --self.roleSpineSkeleton.AnimationState:SetAnimation(0,"YOUXI/IDLE", true)
    --self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ChangeToIDLE1"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
end

function M:ChangeToIDLE2(track)
    --local self = _instance
    --[[local track3 = self.roleSpineSkeleton.AnimationState:GetCurrent(3)
    if track3 then
        track3.AnimationStart = 0
        track3.TimeScale = 0
    end
    local track1 = self.roleSpineSkeleton.AnimationState:GetCurrent(0)
    if track1 then
        track1.AnimationStart = 0
        track1.TimeScale = 0
    end
    self.roleSpineSkeleton.AnimationState:ClearTracks()]]
    --[[self.roleSpineSkeleton.AnimationState:ClearTrack(1)
    self.roleSpineSkeleton.AnimationState:ClearTrack(2)
    self.roleSpineSkeleton.AnimationState:ClearTrack(3)]]
    self.roleSpineSkeleton.AnimationState:ClearTracks()
    --self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    --self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton)
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"2/IDLE", true)
    --self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ChangeToIDLE2"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    
    self.levelTable:Append(function()
        self:ResetRolePos()
        UIHelper.HideView(UIViewDef.BuPoURGame)
        local hallDiyDesignData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
        if hallDiyDesignData.model == 0 then
            hallDiyDesignData.model = 1
            for i,v in pairs(hallDiyDesignData.items or {}) do
                if v.ItemID == 1002206 and v.ItemType == 10022 then
                    v.Model = 1
                    break
                end
            end
            Event.Brocast(InternalEvt.only_refersh_bg)
            self.hallDiyDesignModel:editHomePage(hallDiyDesignData,true,true)
            if self.hallDiyDesignModel:GetMatchSkinID() == 1002206 then
                self.playerModel:updateRoleInfo(hallDiyDesignData.roleID, hallDiyDesignData.skinID,hallDiyDesignData.model,true)
            else
                self.playerModel:roleWearSkin(hallDiyDesignData.roleID, hallDiyDesignData.skinID,hallDiyDesignData.model,true)
            end
        end
    end,2,1)
end

function M:ChangeToIDLE3(track)
    self.isPlayingGame = false
    local go = self.go
    if self.normalPosEnter then
        self.normalPosEnter = false
        local newPos = Vector3.New(125,-62,0)
        self.go.transform:DOLocalMove(newPos,0.5)
    else
        go.transform.localPosition = self.origin_local_pos
        go.transform.localScale = self.origin_local_scale
    end
    self.roleSpineSkeleton.AnimationState:ClearTracks()
    --self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"1/IDLE", true)
    self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ChangeToIDLE3"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()
    UIHelper.HideView(UIViewDef.BuPoURGame)
end

function M:ResetRolePos()
    self.isPlayingGame = false
    if self.origin_local_pos and self.origin_local_scale then
        if self.normalPosEnter then
            self.normalPosEnter = false
            local newPos = Vector3.New(125,-62,0)
            self.go.transform:DOLocalMove(newPos,0.5)
        else
            local go = self.go
            go.transform.localPosition = self.origin_local_pos
            go.transform.localScale = self.origin_local_scale
        end
    end
end

function M:UrSkinChangeState()
    --[[local track3 = self.roleSpineSkeleton.AnimationState:GetCurrent(3)
    if track3 then
        track3.AnimationStart = 0
        track3.TimeScale = 0
    end
    local track1 = self.roleSpineSkeleton.AnimationState:GetCurrent(0)
    if track1 then
        track1.AnimationStart = 0
        track1.TimeScale = 0
    end
    self.roleSpineSkeleton.AnimationState:ClearTracks()
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"2/IDLE", true)
    self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton)
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()]]


end

--触发spine 点击事件
function M:TriggerClick(go,role_id,skin_id,model)

    if self.isPlayingGame then
        return
    end
    local state = self.spineInteractive:DisableInterAccordingLevel()
    if state then
        return
    end
    self.spineInteractive.role_id     = role_id
    self.spineInteractive.skin_id     = skin_id
    self.spineInteractive.model       = model

    self.spineInteractive.elemsBinder = CommonHelper.GetUIElemBinder(go)
    local body_part,part_configs = self.spineInteractive:GetTriggerBodyPartAndConfig()
    if body_part == nil then
        return
    end

    local realPart = EnumDefine.BodyPartType.Other
    if body_part == EnumDefine.BodyPartType.Chest and model == 0 then
        realPart = EnumDefine.BodyPartType.Chest
    elseif body_part == EnumDefine.BodyPartType.Foot and model == 0 then
        realPart = EnumDefine.BodyPartType.Foot
    elseif body_part == EnumDefine.BodyPartType.Head and model == 1 then
        realPart = EnumDefine.BodyPartType.Head
    elseif body_part == EnumDefine.BodyPartType.Mechanism then
        local isShow = UIHelper.IsViewShow(UIViewDef.Matching)
        if not isShow then
            SoundManager.Play(PrefsKey.bupour_game_enter, SoundType.UI)
            self:EnterGame()
            return
        end
    end
    self.spineInteractive:PlayByBodyPart(realPart,part_configs)
    if self.spineInteractive.cur_inter_level == EnumDefine.InterLevel.Action then
        --成功播放了动作
        self:HideActiveEffGo()
        local effTime = 1
        if realPart == EnumDefine.BodyPartType.Chest then
            self.activeEffGo = {self.spineBinder.fX_Tengman}
            effTime = 12
        elseif realPart == EnumDefine.BodyPartType.Foot then
            self.activeEffGo = {self.spineBinder.fX_XuLi}
            effTime = 9
        elseif realPart == EnumDefine.BodyPartType.Head then
            self.activeEffGo = {self.spineBinder.fX_flowerBF,self.spineBinder.fXroot1,self.spineBinder.fXroot2}
            effTime = 14
        end
        self:ActiveEffGo()
        self.timerTable:Append(function()
            self:HideActiveEffGo()
        end,effTime,1)
    end
    return body_part
end

function M:ActiveEffGo()
    for i,go in pairs(self.activeEffGo or {}) do
        go:SetActive(true)
    end
end

function M:HideActiveEffGo()
    for i,go in pairs(self.activeEffGo or {}) do
        go:SetActive(false)
    end
    self.activeEffGo = {}
    if self.timerTable then
        self.timerTable:Clear()
    end
end

function M:EnterGame()
    if not self.isPlayingGame then
        self.isPlayingGame = true
        --self.roleSpineSkeleton.AnimationState:ClearTracks()
        --[[local track = self.roleSpineSkeleton.AnimationState:GetCurrent(1)
        if track then
            track.AnimationStart = 1
            track.TimeScale = 0
        end]]
        --[[
        self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton)
        self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()]]
        local hallDiyDesignData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
        if hallDiyDesignData.model == 1 then
            self.roleSpineSkeleton.AnimationState:SetAnimation(0,"YOUXI/IDLE2", false)
            self.timerTable:Append(function()
                self.roleSpineSkeleton.AnimationState:SetAnimation(0,"YOUXI/IDLE", true)
                self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()
            end,0.1,1)
            hallDiyDesignData.model = 0
            for i,v in pairs(hallDiyDesignData.items or {}) do
                if v.ItemID == 1002206 and v.ItemType == 10022 then
                    v.Model = 0
                    break
                end
            end
            Event.Brocast(InternalEvt.only_refersh_bg)
            self.hallDiyDesignModel:editHomePage(hallDiyDesignData,true,true)
            if self.hallDiyDesignModel:GetMatchSkinID() == 1002206 then
                self.playerModel:updateRoleInfo(hallDiyDesignData.roleID, hallDiyDesignData.skinID,hallDiyDesignData.model,true)
            else
                self.playerModel:roleWearSkin(hallDiyDesignData.roleID, hallDiyDesignData.skinID,hallDiyDesignData.model,true)
            end
        else
            self.roleSpineSkeleton.AnimationState:SetAnimation(0,"YOUXI/IDLE2", false)
            self.timerTable:Append(function()
                self.roleSpineSkeleton.AnimationState:SetAnimation(0,"YOUXI/IDLE", true)
            end,0.1,1)
        end
        UIHelper.ShowView(UIViewDef.BuPoURGame)
        Event.Brocast(InternalEvt.skin_game_trigger,true,1002206)
    end
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Destroy()
    self:OnUnInitEvent()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.levelTable then
        self.levelTable:Clear()
        self.levelTable = nil
    end
end

return M