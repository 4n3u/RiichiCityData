local M          = class()
local TimerTable = require "Common/TimerTable"
local WaitTime   = 5
function M:ctor(go,parent)
    self.go               = go
    self.parent           = parent
    self.skeleton         = nil
    self.spineInteractive = nil
    self.isOnDrag         = false
    self.uiCamera         = nil
    self.delegate         = nil
    self.trigger_cfg      = nil
    self.origin_pos       = nil
    self.trigger_polys    = {}
    self.playerModel      = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.timerTable       = TimerTable.new()
    self.countTimer       = nil
    self.static_delegates = nil
    self.shou_done        = false
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    self.uiCamera = GameModules.UIMgr:GetCamera()
    local elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.elemsBinder = elemsBinder
    self.skeleton = elemsBinder.skeleton
    self.trigger_polys = {}
    self.origin_pos = elemsBinder.cupNodeA.localPosition
    elemsBinder.cupNodeA.gameObject:SetActive(false)
    table.insert(self.trigger_polys,{sound = "trigger_1005002_wt_leg", poly = elemsBinder.footTrigger,id = 1 ,anim = "TUI/TUI1" , complate = "TUI/TUI2",track = 2})
    table.insert(self.trigger_polys,{sound = "trigger_1005002_wt_yao", poly = elemsBinder.buttocksTrigger,id = 2,anim = "FUBU/FUBU1",complate = "FUBU/FUBU2",track = 3})
    table.insert(self.trigger_polys,{sound = "trigger_1005002_wt_cl", poly = elemsBinder.chestTrigger,id = 3 ,anim = "XIONG/XION1",complate = "XIONG/XION2",track = 4})
end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.role_spine_cxl_set,0)
    if state == 0 then
        self.skeleton.AnimationState:SetAnimation(5, "ZHUZI", false)
    end
    UITools.AddSelfOnDrag(self, elemsBinder.cupNodeA.gameObject, self.OnDrag,self.OnBeginDragA,self.OnEndDrag)
end

function M:OnDrag(eventData)
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.cupNodeA.position = worldPos
    elemsBinder.cupIkA.position = worldPos
end

function M:OnBeginDragA(eventData)
    if not self.isOnDrag then
        --融合一个去掉箭头的动画
        self.skeleton.AnimationState:SetAnimation(1, "BEIZI", false)
        self.shou_done = false
        self:PlaySound("trigger_1005002_wt_ice")
        self.skeleton.AnimationState:SetAnimation(0,"SHOU1",false)
        local Complete2 = self.skeleton.AnimationState.Complete
        self.delegate = function(track)
            self:OnShouAnimationDone(track)
        end
        Complete2 = Complete2 + self.delegate
        self.skeleton.AnimationState.Complete = Complete2
    end
    self:StopCountTimer()
    self.isOnDrag = true
end

function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10050,1005002,0, audio_name, SoundType.RoleAct)
    return len
end

function M:OnEndDrag(eventData)
    self.isOnDrag = false
    --杯子放回原处
    local elemsBinder = self.elemsBinder
    local worldPos = elemsBinder.cupNodeA.position
    self.trigger_cfg = nil
    for k,v in pairs(self.trigger_polys or {}) do
        if v.poly:OverlapPoint(worldPos) then
            self.trigger_cfg = v
            break
        end
    end
    elemsBinder.cupNodeA.localPosition = self.origin_pos
    elemsBinder.cupNodeA.gameObject:SetActive(false)

    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 

    --播放动画
    self.skeleton.AnimationState:SetEmptyAnimation(1,0)
    local Complete2 = self.skeleton.AnimationState.Complete
    self.delegate = function(track)
        self:OnTriggerEmptyComplate(track)
    end
    Complete2 = Complete2 + self.delegate
    self.skeleton.AnimationState.Complete = Complete2
end

function M:OnTriggerEmptyComplate(track)
    if track.TrackIndex ~= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    if self.trigger_cfg then
        local track = self.skeleton.AnimationState:GetCurrent(self.trigger_cfg.track)
        if track then
            if track.TrackTime >= 30 then
                self.skeleton.AnimationState:SetEmptyAnimation(self.trigger_cfg.track,0)
            end
        end
        self:PlaySound(self.trigger_cfg.sound)
        self.skeleton.AnimationState:SetAnimation(0, self.trigger_cfg.anim, false)
        local Complete2 = self.skeleton.AnimationState.Complete
        self.delegate =  function(track)
            self:OnTriggerAnimationComplate(track)
        end
        Complete2 = Complete2 + self.delegate
        self.skeleton.AnimationState.Complete = Complete2 
    else
        if self.shou_done then
            self.skeleton.AnimationState:SetAnimation(0,"IDLE1", true)
            self.spineInteractive:SetSkinGameState(false)
        else
            local Complete2 = self.skeleton.AnimationState.Complete
            self.delegate = function(track)
                self:OnShouAnimationDone(track)
            end
            Complete2 = Complete2 +  self.delegate
            self.skeleton.AnimationState.Complete = Complete2
        end
    end
end

function M:OnTriggerAnimationComplate(track)
    --触发动画播完了
    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"IDLE1", true)
    if self.trigger_cfg then
        self.spineInteractive:SetSkinGameState(false)
       local track = self.skeleton.AnimationState:SetAnimation(self.trigger_cfg.track,self.trigger_cfg.complate,false)
    end
end

function M:OnShouAnimationDone(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.shou_done = true
    if self.isOnDrag then
        self.skeleton.AnimationState:SetAnimation(0,"IDLE3", true)
    else
        self.skeleton.AnimationState:SetAnimation(0,"IDLE1", true)
        self.spineInteractive:SetSkinGameState(false)
    end
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:StopCountTimer()
    if self.countTimer then
        self.countTimer:Stop()
        self.countTimer = nil
    end
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:StartGame(body_part)

    if body_part == EnumDefine.BodyPartType.Foot then
        local track = self.skeleton.AnimationState:GetCurrent(2)
        local len = 8
        if track then
            if track.TrackTime >= 30 then
                --干
                len = self:PlaySound("trigger_1005002_le_gan")
            else
                --湿
                len = self:PlaySound("trigger_1005002_leg_shi")
            end
        else
            --干
            len = self:PlaySound("trigger_1005002_le_gan")
        end
        local show_nick_name = self.playerModel:GetCurRoleRealName(1005002)
        self.spineInteractive:SetBubbleInfo({left_time = len,content = i18NStr.sound_content_10050_7016,nick_name = show_nick_name})
    end

    if body_part == EnumDefine.BodyPartType.Head then

        local state = csharp.PlayerPrefs.GetInt(PrefsKey.role_spine_cxl_set,0)
        if state == 0 then
            --隐藏球杆
            self.skeleton.AnimationState:SetEmptyAnimation(5,0)
            state = 1
        else
            self.skeleton.AnimationState:SetAnimation(5, "ZHUZI", false)
            state = 0
        end
        csharp.PlayerPrefs.SetInt(PrefsKey.role_spine_cxl_set,state)
    end
    
    if body_part == EnumDefine.BodyPartType.Chest then
        self:PlaySound("trigger_1005002_ch")
        self.skeleton.AnimationState:SetAnimation(0, "FANG", false)
        self.delegate = function(track)
            self:GameReadyAnimationComplate(track)
        end
        --餐盘放平
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
    end 
end


function M:GameReadyAnimationComplate(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0, "IDLE2", true)
    elemsBinder.cupNodeA.gameObject:SetActive(true)
    self:StopCountTimer()

    
    self.countTimer = self.timerTable:Append(function ()
        local Complete2 = self.skeleton.AnimationState.Complete
        self.delegate = function(track)
            self:OnShouAnimationDone(track)
            self.spineInteractive:SetSkinGameState(false)
        end
        Complete2 = Complete2 + self.delegate
        self.skeleton.AnimationState.Complete = Complete2
        self:PlaySound("trigger_1005002_wt_ice")
        self.skeleton.AnimationState:SetAnimation(0, "SHOU2", false)
        elemsBinder.cupNodeA.gameObject:SetActive(false)
        elemsBinder.cupNodeA.localPosition = self.origin_pos
    end,WaitTime,1)
end

function M:RemoveEvent() 
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
end

function M:Destroy()
    self:RemoveEvent()
    self:OnUnInitEvent()
    self:StopCountTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.spineInteractive:SetSkinGameState(false)
end


return M