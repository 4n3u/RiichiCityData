local TimerTable = require "Common/TimerTable"
local M = class()

InternalEvt.skin_game_trigger_bupomixiao = "skin_game_trigger_bupomixiao"
--[[---@class BuPoURSpineInteractive
local _instance = nil]]

function M:ctor(go,parent)
    --_instance = self
    self.go = go
    self.spineBinder = CommonHelper.GetUIElemBinder(go)
    self.roleSpineSkeleton = self.spineBinder.skeleton
    self.animator = self.spineBinder.animator
    self.parent = parent
    self.skeleton = nil
    self.spineInteractive = nil
    self.timerTable = TimerTable.new()
    self:OnInitEvent()

    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.delegates = {
        ["ChangeToIDLE1"] =  function(trarck)
            self:ChangeToIDLE1(trarck) end,
        ["ChangeToIDLE2"] =  function(trarck)
            self:ChangeToIDLE2(trarck) end,
        ["ChangeToIDLE3"] =  function(trarck)
            self:ChangeToIDLE3(trarck) end,
    }
end

function M:SetSpineGo(go)
    self.go = go
    self.spineBinder = CommonHelper.GetUIElemBinder(go)
    self.roleSpineSkeleton = self.spineBinder.skeleton
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
    self.spineBinder.skeleton.Skeleton:SetSkin("Normal")
    self.spineBinder.skeleton.Skeleton:SetToSetupPose()
    self.spineBinder.skeleton:Update(0)
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.skin_game_trigger_bupomixiao,self.OnMiXiaoSpineTrigger)
end

--触发spine 点击事件
function M:OnMiXiaoSpineTrigger(skin_id,role_id)
    --print("触发OnMiXiaoSpineTrigger！ self.isChange："..tostring(self.isChange))
    if self.isChange then
        return
    end
    local isShow = UIHelper.IsViewShow(UIViewDef.Matching)
    if isShow then
        return
    end
    --print("进入变化事件！！！")
    --改变状态
    --先播放完变形动画/特效后，再改数据吧
    self.curRoleId = role_id
    self.curSkinId = skin_id
    self.isChange = true
    self.spineInteractive.cur_inter_level = EnumDefine.InterLevel.Action
    self.roleSpineSkeleton.AnimationState:ClearTrack(0)
    --[[self.roleSpineSkeleton.Skeleton:SetBonesToSetupPose() -- 只重置骨骼到初始姿态
    self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()  -- 只重置插槽附件到初始状态
    self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton) -- 立即应用]]
    self.roleSpineSkeleton.Skeleton:SetBonesToSetupPose() -- 只重置骨骼到初始姿态
    self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()  -- 只重置插槽附件到初始状态
    if self.curSkinId == 1005702 then
        SoundManager.PlayWithPath("1005701", "se_skin_click_1005702", SoundType.UIBg)
        self.roleSpineSkeleton.AnimationState:SetAnimation(0,"HEAD",false)
        local Complete = self.roleSpineSkeleton.AnimationState.Complete
        Complete = Complete + self.delegates["ChangeToIDLE3"]
        self.roleSpineSkeleton.AnimationState.Complete = Complete
        self.animator:Play("1005702_HEAD",0,0)
        return
    end
    local audio_name = ""
    local hallDiyDesignData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    local newModel = hallDiyDesignData.model == 0 and 1 or 0
    if newModel == 1 then
        if skin_id == 0 then
            audio_name = "se_skin_change_10057"
        elseif skin_id == 1005701 then
            audio_name = "se_skin_change_1005701"
        elseif skin_id == 1005703 then
            audio_name = "se_skin_change_1005703"
        end
        SoundManager.PlayWithPath("1005701", audio_name, SoundType.UIBg)
        --播放变形
        self.roleSpineSkeleton.AnimationState:SetAnimation(1,"HEAD1",false)
        local Complete = self.roleSpineSkeleton.AnimationState.Complete
        Complete = Complete + self.delegates["ChangeToIDLE2"]
        self.roleSpineSkeleton.AnimationState.Complete = Complete
        local changeToRobotAni = self:GetAnimatorStr(true)
        self.animator:Play(changeToRobotAni,0,0)
    else
        audio_name = "se_skin_change_revert"
        SoundManager.PlayWithPath("1005701", audio_name, SoundType.UIBg)
        --播放变形为人特效
        self.roleSpineSkeleton.AnimationState:SetAnimation(1,"HEAD2",false)
        local Complete = self.roleSpineSkeleton.AnimationState.Complete
        Complete = Complete + self.delegates["ChangeToIDLE1"]
        self.roleSpineSkeleton.AnimationState.Complete = Complete
        local changeToRobotAni = self:GetAnimatorStr()
        self.animator:Play(changeToRobotAni,0,0)
       --[[ self.timerTable:Append(function()
            self.roleSpineSkeleton.AnimationState:SetAnimation(0,"IDLE1",true)
            self:ChangeModel(newModel,role_id,skin_id)
        end,0.5,1)]]
    end

end

function M:GetAnimatorStr(isChangeRobot)
    local changeToRobotAni
    if self.curSkinId == 0 then
        changeToRobotAni = isChangeRobot and "10057Anim_HEAD1" or "10057Anim_HEAD2"
    elseif self.curSkinId == 1005701 then
        changeToRobotAni = isChangeRobot and "1005701_HEAD1" or "1005701_HEAD2"
    elseif self.curSkinId == 1005703 then
        changeToRobotAni = isChangeRobot and "1005703_HEAD1" or "1005703_HEAD2"
    end
    return changeToRobotAni
end

function M:ChangeModel(newModel,role_id,skin_id)
    local curRoleId = role_id
    local curSkinId = skin_id
    local hallDiyDesignData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    hallDiyDesignData.model = newModel
    for i,v in pairs(hallDiyDesignData.items or {}) do
        if v.ItemID == curSkinId and v.ItemType == curRoleId then
            v.Model = newModel
            break
        end
    end
    self.hallDiyDesignModel:editHomePage(hallDiyDesignData,true,true)
    if self.hallDiyDesignModel:GetMatchSkinID() == curSkinId then
        self.playerModel:updateRoleInfo(hallDiyDesignData.roleID, hallDiyDesignData.skinID,hallDiyDesignData.model,true)
    else
        self.playerModel:roleWearSkin(hallDiyDesignData.roleID, hallDiyDesignData.skinID,hallDiyDesignData.model,true)
    end
    --等一帧左右再允许切换表情之类，不然此时虽然回调切换状态但是还没渲染
    self.timerTable:Append(function()
        self.isChange = false
        self.spineInteractive.cur_inter_level = nil
    end,0.02,1)
end


function M:ChangeToIDLE1(track)
    self.roleSpineSkeleton.AnimationState:ClearTrack(1)
    --self.roleSpineSkeleton.Skeleton:SetToSetupPose()
   --[[ self.roleSpineSkeleton.Skeleton:SetBonesToSetupPose() -- 只重置骨骼到初始姿态（数据层面，无视觉闪现）
    self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()  -- 只重置插槽附件到初始状态（Skin数据层面）
    self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton) -- 立即应用轨道清空状态，无残留]]
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"IDLE1", true)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ChangeToIDLE1"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    self:ChangeModel(0,self.curRoleId,self.curSkinId)
    --[[if self.curSkinId == 1005701 then
        self.animator:Play("1005701_Loop",0,0)
    end]]
    --self.roleSpineSkeleton.Skeleton:UpdateMesh()
    --[[self.roleSpineSkeleton.Skeleton:Update(0)
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    self.roleSpineSkeleton:LateUpdate()]]
    --self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()
    local track = self.roleSpineSkeleton.AnimationState:GetCurrent(0)
    if track then
        track.AnimationStart = 0
        track.TimeScale = 1
        track.MixDuration = 0
    end
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
end

function M:ChangeToIDLE2(track)
    self.roleSpineSkeleton.AnimationState:ClearTrack(1)
    --self.roleSpineSkeleton.Skeleton:SetToSetupPose()
    --[[self.roleSpineSkeleton.Skeleton:SetBonesToSetupPose() -- 只重置骨骼到初始姿态
    self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()  -- 只重置插槽附件到初始状态
    self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton) -- 立即应用]]
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"IDLE2", true)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ChangeToIDLE2"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    self:ChangeModel(1,self.curRoleId,self.curSkinId)
    if self.curSkinId == 1005701 then
        self.animator:Play("1005701_Loop",0,0)
    end
    local track = self.roleSpineSkeleton.AnimationState:GetCurrent(0)
    if track then
        track.AnimationStart = 0
        track.TimeScale = 1
        track.MixDuration = 0
    end
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    --self.roleSpineSkeleton.Skeleton:UpdateMesh()
    --[[self.roleSpineSkeleton.Skeleton:Update(0)
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    self.roleSpineSkeleton:LateUpdate()]]
    --self.roleSpineSkeleton.Skeleton:SetSlotsToSetupPose()
end

function M:ChangeToIDLE3(track)
    self.roleSpineSkeleton.AnimationState:ClearTracks()
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"IDLE", true)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ChangeToIDLE3"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    self.isChange = false
    self.spineInteractive.cur_inter_level = nil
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
end

return M