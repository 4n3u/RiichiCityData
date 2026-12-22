-- --ins 交互
--一个角色的多个SkeletonGriphic 可以同时触发
--同时还要兼顾立绘的情况

local TimerTable = require "Common/TimerTable"
local M = class()

local BodyPartType  = EnumDefine.BodyPartType
local DefaultBinder = "skeleton"
local DMM_BAN_INTERACT_SKIN_ID = 1002108

--可能的点击部位
local Body2Name = {
    [BodyPartType.Foot]       = "foot",
    [BodyPartType.Chest]      = "chest",
    [BodyPartType.Butterfly]  = "butterfly",
    [BodyPartType.Head]       = "head",
    [BodyPartType.Buttocks]   = "buttocks",
    [BodyPartType.Mechanism]  = "mechanism",
    [BodyPartType.Mechanism2]  = "mechanism2",
    [BodyPartType.Skateboard] = "skateboard",
    [BodyPartType.Motorcycle] = "motorcycle",
    [BodyPartType.Expand]     = "expand",
    [BodyPartType.Ext1]       = "ext1",
    [BodyPartType.Ext2]       = "ext2",
    [BodyPartType.Expand2]     = "expand2",
    [BodyPartType.Expand3]     = "expand3",
    [BodyPartType.Expand4]     = "expand4",
}

local get_body_part_by_name = function(name)
    for k,v in pairs(Body2Name or {} ) do
        if v == name then
            return k
        end
        
    end
end

local function IsDMMBanInteract(body_part, skin_id)
    return AppInfo.Channel == ChannelName.dmm
        and skin_id == DMM_BAN_INTERACT_SKIN_ID
        and body_part == BodyPartType.Buttocks
end

--绑定的Type
local BindType = {
    Spine = 1,
    Img   = 2,
}

--点击角色的音效
local role_click_sounds = {
    5004, 5005, 5006
}

local RobotSkin = {
    ["5004"] = "JIQIREN/KAIXIN",
    ["5005"] = "JIQIREN/QIQIU",
    ["5006"] = "JIQIREN/HAIXIU",
    ["5007"] = "JIQIREN/WEIXIAO",
    ["5008"] = "JIQIREN/QIQIU",
    ["5009"] = "JIQIREN/YANHUA",
}

function M:ctor(parent)
    self.parent            = parent
    self.timerTable        = nil
    self.uiCamera          = nil
    self.is_mobile         = false
    self.elemsBinder       = nil
    self.autoMsgBox        = nil
    self.playerModel       = nil
    self.play_sound_idx    = 0
    self.can_play_next     = false
    self.cur_inter_level   = nil
    self.delay_timer       = nil
    self.cur_dalay_val     = 0
    self.cur_show_time     = 0
    self.pieceSkeleton     = nil
    self.skin_game_playing = false
    ---@type InteractiveModel
    self.interactiveModel  =  nil
    self.delegates         = {}
    self.user_id           = 0
    self:Init()
end

function M:Init()
    self.interactiveModel = GameModules.ModelMgr:GetModel(EModelType.InteractiveModel)
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.is_mobile = csharp.Application.isMobilePlatform
    self.timerTable = TimerTable.new()
    self.user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
end

--初始化spine状态
function M:InitAnim(go,role_id,skin_id,model)

    local inter_cfg = self:GetInterCfg(role_id,skin_id)
    if inter_cfg == nil then
        return
    end
    --重置动画
    local elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.elemsBinder = elemsBinder
    for k, cfg in pairs(inter_cfg or {}) do
        if cfg.binder ~= "" and cfg.binder ~= DefaultBinder then
            local idle_name = self.interactiveModel:GetIdleAnim(self.user_id,role_id,skin_id,model,cfg.binder)
            if idle_name and idle_name ~= "" then
                local binderGo = elemsBinder[cfg.binder]
                if binderGo then
                    local binderEle = CommonHelper.GetUIElemBinder(binderGo)
                    --保险一点，判断是否有这个动画
                    local len = FunctionUtil.GetSpineAnimationDuration2(binderEle.skeleton.AnimationState,idle_name)
                    if len ~= nil then

                        binderEle.skeleton.AnimationState:SetAnimation(0,idle_name,true)
                    end
                end
            end
        else
            local idle_name
            if skin_id == 1002107 then
                self:SetXczUrSkinState(elemsBinder,"Normal")
                local siwaSliderValue = tonumber(csharp.PlayerPrefs.GetString(PrefsKey.siwaSlider, "1"))
                local animation_name = "siwa"
                elemsBinder.skeleton.AnimationState:SetAnimation(1,animation_name,true)
                local track = elemsBinder.skeleton.AnimationState:SetAnimation(1,animation_name, false)
                local total_time = FunctionUtil.GetSpineAnimationDuration2(elemsBinder.skeleton.AnimationState,animation_name)
                track.TimeScale = 0
                track.AnimationStart = total_time * siwaSliderValue
                local biaoqingIndex = csharp.PlayerPrefs.GetInt(PrefsKey.biaoqing, 1)
                idle_name = "BIAOQING"..biaoqingIndex.."/IDLE"

            elseif skin_id == 1003406 then
                self:SetAierXiUrSkinState(elemsBinder,"Normal")

            elseif skin_id == 1004104 then
                self:SetSzSpSkin(elemsBinder,"Normal","Normal")
            elseif skin_id == 1003606 then
                self:SetHzySpSkinState(elemsBinder)
            elseif skin_id == 1002206 then --不破UR也需要初始化不同状态的动作
                if model == 0 then
                    idle_name = "1/IDLE"
                elseif model == 1 then
                    idle_name = "2/IDLE"
                end
            elseif role_id == EnumDefine.SpecialRole.MiXiao and skin_id ~= 1005702 then --不破弥霄也需要初始化不同状态的动作
                if model == 0 then
                    idle_name = "IDLE1"
                elseif model == 1 then
                    idle_name = "IDLE2"
                    if skin_id == 1005701 then
                        elemsBinder.animator:Play("1005701_Loop",0,0)
                    end
                end
            else
                if skin_id == 1003604 then
                    self:SetRobotSkinState(elemsBinder,"Normal")
                end
                idle_name = self.interactiveModel:GetIdleAnim(self.user_id,role_id,skin_id,model,DefaultBinder)
            end
            if idle_name and idle_name ~= "" then
                local len = FunctionUtil.GetSpineAnimationDuration2(elemsBinder.skeleton.AnimationState,idle_name)
                if len ~= nil then
                    elemsBinder.skeleton.AnimationState:SetAnimation(0,idle_name,true)
                end
            end
        end
    end
    self.cur_inter_level = nil
end

function M:SetAutoMsgBox(ins)
    self.autoMsgBox = ins
end

--登录触发
function M:TriggerLogin(role_id,skin_id,model)
    
    log("the skin_id is login %s",skin_id)
    self.role_id = role_id
    self.skin_id = skin_id
    self.model = model

    local sound_id = 5003
    if skin_id == nil or skin_id == 0 then
        sound_id = 5002
    end
    if skin_id == 1002401 or skin_id == 1002403 or skin_id == 1003502 or skin_id == 1004102 or skin_id == 1004802 or skin_id == 1005702 then
        sound_id = 5002
    end
    
    --2025年？XXX
    local curDateTime = csharp.DateTime.Now
    if curDateTime.Year == 2025 then
        if DateUtil.IsInDay(1, 1) then
            sound_id = 6002
        elseif DateUtil.IsInDay(2, 14) then
            sound_id = 6003
        elseif DateUtil.IsInDay(4, 1) then
            sound_id = 6004
        elseif DateUtil.IsInDay(8, 29) then  -- 7-7
            sound_id = 6005
        elseif DateUtil.IsInDay(10, 6) then  --8-15
            sound_id = 6006
        elseif DateUtil.IsInDay(10, 31) then
            sound_id = 6007
        elseif DateUtil.IsInDay(12, 25) then
            sound_id = 6008
        end
    else
        if DateUtil.IsInDay(1, 1) then
            sound_id = 6002
        elseif DateUtil.IsInDay(2, 14) then
            sound_id = 6003
        elseif DateUtil.IsInDay(4, 1) then
            sound_id = 6004
        elseif DateUtil.IsInLunarDay(7, 7) then
            sound_id = 6005
        elseif DateUtil.IsInLunarDay(8, 15) then
            sound_id = 6006
        elseif DateUtil.IsInDay(10, 31) then
            sound_id = 6007
        elseif DateUtil.IsInDay(12, 25) then
            sound_id = 6008
        end
    end
    self.cur_inter_level = EnumDefine.InterLevel.Expression
    self:PlaySoundPopMsgBox(sound_id)
end

function M:GetBodyNames()
    return Body2Name
end

--触发spine 点击事件
function M:TriggerClick(go,role_id,skin_id,model)

    if self.skin_game_playing then
        if skin_id == 1002304 then
            Event.Brocast(InternalEvt.skin_game_trigger_yc,skin_id,0)
        end
        return
    end
    local state = self:DisableInterAccordingLevel()

    if state then
        return 
    end
    ---判断点击部位
    self.role_id     = role_id
    self.skin_id     = skin_id
    self.model       = model
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)

    if self.elemsBinder then
        self.pieceSkeleton = self.elemsBinder.pieceSkeleton
    end

    local body_part,part_configs = self:GetTriggerBodyPartAndConfig()
    if body_part == nil then
        return
    end
    -- 匹配界面中的开司皮肤统一走普通语音和表情。
    if (skin_id == 2001401 or skin_id == 2001402 or skin_id == 2001403) and UIHelper.IsViewShow(UIViewDef.Matching) then
        body_part = BodyPartType.Other
    end

    if skin_id == 1005002 and body_part == BodyPartType.Chest then
        self:TriggerSkinGame(self.skin_id,self.elemsBinder,body_part)
        return
    end

    if skin_id == 1004404 and body_part ~= BodyPartType.Other then
        Event.Brocast(InternalEvt.common_skin_part_trigger,skin_id,body_part)
        return
    end
    
    if skin_id == 1004104 and body_part ~= BodyPartType.Other then
     
        Event.Brocast(InternalEvt.common_skin_part_trigger,skin_id,body_part)
        return
    end
    if skin_id == 1003606 and body_part ~= BodyPartType.Other then
        Event.Brocast(InternalEvt.common_skin_part_trigger,skin_id,body_part)
        return
    end

    if skin_id == 1005005  then
        -- Hall and MatchingView can own separate instances of this skin.
        local interactive = self.parent and self.parent.cxlURInteractive
        if interactive then
            interactive:Trigger(body_part,part_configs)
        else
            Event.Brocast(InternalEvt.common_skin_part_trigger,skin_id,body_part,part_configs)
        end
        return
    end
    
    if skin_id == 1005003 and body_part ~= BodyPartType.Other then
        self:TriggerSkinGame(self.skin_id,self.elemsBinder,body_part)
        return
    end

    if skin_id == 1001604 and body_part ~= BodyPartType.Other then
        self:TriggerSkinGame(self.skin_id,self.elemsBinder,body_part)
        return
    end

    if skin_id == 1001505 and body_part ~= BodyPartType.Other then

        Event.Brocast(InternalEvt.on_yinwu_spine_trigger,skin_id,body_part)
        return body_part
    end

    if skin_id == 1003505 and body_part ~= BodyPartType.Other then
        Event.Brocast(InternalEvt.on_ry_sp_trigger,skin_id,body_part)
        return body_part
    end

    if skin_id == 1003406  and body_part ~= BodyPartType.Other then
        
        Event.Brocast(InternalEvt.on_aierxi_ur_trigger,skin_id,body_part)
        return body_part
    end


    if skin_id == 1001105 and body_part ~= BodyPartType.Other then
        Event.Brocast(InternalEvt.on_mny_sp_trigger,skin_id,body_part)
        return body_part
    end

    if body_part == BodyPartType.Mechanism or body_part == BodyPartType.Mechanism2 then
        self:TriggerSkinGame(self.skin_id,self.elemsBinder,body_part)
        return 
    end

    if body_part == BodyPartType.Ext1 then
        self:TriggerAnimationTimeLine(skin_id,1,self.elemsBinder)
        return
    end

    if body_part == BodyPartType.Ext2 then
        self:TriggerAnimationTimeLine(skin_id,2,self.elemsBinder)
        return
    end

    if body_part == BodyPartType.Foot and skin_id == 1005002 then
        Event.Brocast(InternalEvt.skin_game_trigger_cxlinsp,skin_id,body_part)
    end

    if body_part == BodyPartType.Head and skin_id == 1005002 then
        Event.Brocast(InternalEvt.skin_game_trigger_cxlinsp,skin_id,body_part)
        return
    end

    if body_part == BodyPartType.Chest and role_id == 10057 then
        Event.Brocast(InternalEvt.skin_game_trigger_bupomixiao,skin_id,role_id)
        return
    end

    --该皮肤IDLE2状态下点击任意地方，触发变换形态
    if body_part == BodyPartType.Other and skin_id == 1002108 then
        local track = self.elemsBinder.skeleton.AnimationState:GetCurrent(0)
        if track then
            local name = FunctionUtil.GetSpineAnimationName(track.Animation)
            if name == "LDIE2" then
                self:PlayByBodyPart(BodyPartType.Head,part_configs)
                return
            end
        end
    end

    if skin_id == 1005103 then
        Event.Brocast(InternalEvt.on_slfnsp_spine_trigger,skin_id,body_part,part_configs)
        return body_part
    end

    if skin_id == 1006502 then
        Event.Brocast(InternalEvt.on_qiongxiansp_spine_trigger,skin_id,body_part,part_configs)
        return body_part
    end

    if skin_id == 1001703 then
        Event.Brocast(InternalEvt.on_jmqssp_spine_trigger,skin_id,body_part,part_configs)
        return body_part
    end

    if skin_id == 1001803 then
        Event.Brocast(InternalEvt.on_jslnsp_spine_trigger,skin_id,body_part,part_configs)
        return body_part
    end

    if skin_id == 1006603 then
        Event.Brocast(InternalEvt.on_luoqiya_sp_trigger,skin_id,body_part,part_configs)
        return body_part
    end

    if skin_id == 1006702 then
        Event.Brocast(InternalEvt.on_yxnsp_spine_trigger,skin_id,body_part,part_configs)
        return body_part
    end

    if skin_id == 2001402 and body_part ~= BodyPartType.Other then
        Event.Brocast(InternalEvt.on_ytkssp_spine_trigger,skin_id,body_part,part_configs)
        return body_part
    end

    if skin_id == 2001401 and body_part ~= BodyPartType.Other then
        Event.Brocast(InternalEvt.on_ytksjx_spine_trigger,skin_id,body_part,part_configs)
        return body_part
    end

    if skin_id == 2001403 and body_part ~= BodyPartType.Other then
        Event.Brocast(InternalEvt.on_ytkssp3_spine_trigger,skin_id,body_part,part_configs)
        return body_part
    end

    self:PlayByBodyPart(body_part,part_configs)
    return body_part
end

--- 触发送礼交互
function M:TriggerSendGift(go,role_id,skin_id,model,sound_id)
    if go == nil or role_id == nil or skin_id == nil or sound_id == nil then
        return
    end
    local elemsBinder = CommonHelper.GetUIElemBinder(go)
    if elemsBinder == nil then
        return
    end
    local inter_config = self:GetInterCfg(role_id,skin_id)
    if inter_config == nil then
        return
    end
    
    self.role_id      = role_id
    self.skin_id      = skin_id
    self.model        = model
    self.elemsBinder  = elemsBinder

    for k,cfg in pairs(inter_config or {}) do
        local enter_name = "enter_"..sound_id
        local face_name = cfg[enter_name]
        if face_name == nil or face_name == "" then
            return
        end

        local aimBinder = nil
        if cfg.binder ~= "" and cfg.binder ~= DefaultBinder and elemsBinder then
            local go = elemsBinder[cfg.binder]
            if go then
                aimBinder = CommonHelper.GetUIElemBinder(go) 
            end
        else
            aimBinder = elemsBinder
        end

        if aimBinder then
            --设置表情
            self:SetSkin(aimBinder,self.skin_id,face_name,sound_id)
        end
    end
end

function M:TriggerAimAnimation(go,part_name,role_id,skin_id,model)
    self.role_id      = role_id
    self.skin_id      = skin_id
    self.model        = model
    self.isCusPlaying = true
    self.elemsBinder  = CommonHelper.GetUIElemBinder(go)
    local state = self:DisableInterAccordingLevel()
    if state then
        return
    end
    local trigger_config = self:GetInterCfg(role_id,skin_id)
    local body_part = get_body_part_by_name(part_name)
    self:PlayByBodyPart(body_part,trigger_config)
end

---根据部位触发
function M:PlayByBodyPart(body_part,part_configs,isBanEmoji)
    if body_part == nil then
        return
    end
    if IsDMMBanInteract(body_part, self.skin_id) then
        body_part = BodyPartType.Other
        isBanEmoji = true
    end
    self.delegates = {}
    if body_part == BodyPartType.Other then
        local clickSounds = role_click_sounds
        if self.skin_id == 1004203 then --银的这个SP皮肤强制不播放5004这句话
            clickSounds = { 5005, 5006 }
        end
        self.play_sound_idx = self.play_sound_idx + 1
        if self.play_sound_idx > #clickSounds then
            self.play_sound_idx = 1
        end
        local sound_name = clickSounds[self.play_sound_idx]
        if not isBanEmoji then --有些皮肤某些状态下点击其他地方禁止表情，但是不禁对话
            for k,cfg in pairs(part_configs or {}) do
                local face_name = cfg["enter_"..sound_name]
                if face_name and face_name ~= "" then
                    local aimBinder = nil
                    local binder = cfg.binder
                    if binder ~= "" and binder ~= DefaultBinder and self.elemsBinder then
                        local go = self.elemsBinder[binder]
                        if go then
                            aimBinder = CommonHelper.GetUIElemBinder(go)
                        end
                    else
                        aimBinder = self.elemsBinder
                    end
                    if aimBinder and aimBinder.skeleton then
                        self:SetSkin(aimBinder,self.skin_id,face_name,sound_name)
                    end
                end
            end
        end

        --醒来？
        if self.skin_id == 1005005 then
            if self.parent.cxlURInteractive then
                if not self.parent.cxlURInteractive:GetIsWake() then
                    return
                end
            end
        end

        self:PlaySoundPopMsgBox(sound_name)
        self.cur_inter_level  = EnumDefine.InterLevel.Expression
        Event.Brocast(InternalEvt.SHOW_HALL_DESIGN_CHANGE,true)
    else

        local stop_anim_inter_level = false
        local trigger_sound = nil
        local trigger_effect = nil
        local role_effect = nil
        local subtitle = nil
        local cache_stage = nil
        local eff_animator_name = nil
        for k,cfg in pairs(part_configs or {}) do
            local part_name = Body2Name[body_part] or "none" 
            local trigger_config = cfg[part_name]
            ---获取当前的动画
            if trigger_config and trigger_config.anim then
                --访问root config
                trigger_sound = trigger_config.sound
                subtitle = trigger_config.subtitle
                trigger_effect = trigger_config.effect
                role_effect = trigger_config.role_effect
                cache_stage = trigger_config.cache_stage
                eff_animator_name = trigger_config.eff_animator_name
                local trigger_anim_name = trigger_config.anim
                local back_anim_name = trigger_config.back
                if trigger_anim_name then
                    local aimBinder = nil
                    local binder = cfg.binder
                    if binder ~= "" and binder ~= DefaultBinder and self.elemsBinder then
                        local go =  self.elemsBinder[binder]
                        if go then
                            aimBinder = CommonHelper.GetUIElemBinder(go)
                        end
                    else
                        aimBinder = self.elemsBinder
                    end

                    if aimBinder and aimBinder.skeleton then
                        --有转换条件的
                        if trigger_config.when then
                            local track = aimBinder.skeleton.AnimationState:GetCurrent(0)
                            if track then
                                local name = FunctionUtil.GetSpineAnimationName(track.Animation)
                                local trans_config = nil
                                for _,v in pairs(trigger_config.when or {}) do
                                    if v.cur == name then
                                        trans_config = v
                                        break
                                    end
                                end

                                if trans_config then
                                    trigger_anim_name = trans_config.anim
                                    back_anim_name = trans_config.back
                                    trigger_sound = trans_config.sound
                                    subtitle = trans_config.subtitle
                                    trigger_effect = trans_config.effect
                                    role_effect = trans_config.role_effect
                                    cache_stage = trans_config.cache_stage
                                    eff_animator_name = trans_config.eff_animator_name
                                end
                            end
                        end

                        local stage = self.interactiveModel:GetAnimationStage(self.user_id,self.role_id,self.skin_id,self.model,binder)
                    
                        local start_suffix = (stage ~= nil and stage ~= "") and stage.."/" or ""
                        --跳回同一个动画，可以被打断
                        if trigger_anim_name == back_anim_name then
                            stop_anim_inter_level = true
                            local len = FunctionUtil.GetSpineAnimationDuration2(aimBinder.skeleton.AnimationState,start_suffix..trigger_anim_name)
                            if len ~= nil then
                                aimBinder.skeleton.AnimationState:SetAnimation(0,start_suffix..trigger_anim_name,true)
                            end                         
                        else
                            local len = FunctionUtil.GetSpineAnimationDuration2(aimBinder.skeleton.AnimationState,start_suffix..trigger_anim_name)
                            if len ~= nil then
                                aimBinder.skeleton.AnimationState:SetAnimation(0,start_suffix..trigger_anim_name,false)
                                self.delegates[cfg.binder] = function (trarck)
                                    self:OnAnimationComplete(cfg.binder,back_anim_name,trarck)
                                end
                                local Complete = aimBinder.skeleton.AnimationState.Complete
                                Complete = Complete + self.delegates[cfg.binder]
                                aimBinder.skeleton.AnimationState.Complete = Complete
                            end
                        end


                        if trigger_config.cache_anim == 1 then --缓存交互状态
                            --缓存这次动画交互动作
                            self.interactiveModel:SetCacheInfo(self.user_id,self.role_id,self.skin_id,self.model,binder,trigger_anim_name)
                        elseif trigger_config.cache_back_anim == 1 then
                            self.interactiveModel:SetCacheInfo(self.user_id,self.role_id,self.skin_id,self.model,binder,back_anim_name)
                        elseif cache_stage then
                            self.interactiveModel:SetCacheInfo(self.user_id,self.role_id,self.skin_id,self.model,binder,back_anim_name,cache_stage)
                        end

                        if aimBinder and aimBinder.eff_animator and eff_animator_name and eff_animator_name ~= "" then
                            aimBinder.eff_animator:Play(eff_animator_name,0,0)
                        end
                    end
                end
            end

            if trigger_sound then
                self:PlaySoundPopMsgBox(trigger_sound,subtitle,true)
                Event.Brocast(InternalEvt.SHOW_HALL_DESIGN_CHANGE,false)
            else
                Event.Brocast(InternalEvt.SHOW_HALL_DESIGN_CHANGE,true)
            end

            if trigger_effect then
                SoundManager.PlayWithPath(self.role_id, trigger_effect, SoundType.UI)
            end

            if role_effect then
                SoundManager.PlayWithPathByRole(self.role_id,role_effect,SoundType.RoleAct,self.role_id)
            end

            if not stop_anim_inter_level then
                self.cur_inter_level  = EnumDefine.InterLevel.Action 
            end
        end
    end
end

--动画播完
function M:OnAnimationComplete(binder,back_anim_name,track)

    local trackIdx = track.TrackIndex 
    if trackIdx >= 1 then
        return
    end
    
    if self.skin_game_playing then
        return
    end
    local reset_anim_name = back_anim_name or "Idle"
    local aimBinder = nil
    if binder ~= "" and binder ~= DefaultBinder and self.elemsBinder then
        local go = self.elemsBinder[binder]
        if go then
            aimBinder = CommonHelper.GetUIElemBinder(go)
        end
    else
        aimBinder = self.elemsBinder
    end

    if aimBinder == nil then
        self.cur_inter_level = nil
        return
    end

    local stage = self.interactiveModel:GetAnimationStage(self.user_id,self.role_id,self.skin_id,self.model,binder)
    local start_suffix = (stage ~= nil and stage ~= "") and stage.."/" or ""
    reset_anim_name = start_suffix..reset_anim_name

    local len = FunctionUtil.GetSpineAnimationDuration2(aimBinder.skeleton.AnimationState,reset_anim_name)
    if len ~= nil then
        aimBinder.skeleton.AnimationState:SetAnimation(0,reset_anim_name,true)
    end

    if self.pieceSkeleton then
        self.pieceSkeleton:Initialize(true)
    end
    local delegate = self.delegates[binder]
    if delegate then
        local Complete = aimBinder.skeleton.AnimationState.Complete
        Complete = Complete - delegate
        aimBinder.skeleton.AnimationState.Complete = Complete
        self.delegates[binder] = nil
    end


    local count = 0
    for k,v in pairs(self.delegates or {}) do
        count = count + 1
    end

    --最后一个播放才算完成
    if count <= 0 then
        self.cur_inter_level = nil
        if self.isCusPlaying then
            self.cur_inter_level = nil
            self.isCusPlaying = false
        end
    end
end


function M:DisableAimAnimation()
    self.isCusPlaying = false
    self.cur_inter_level = nil
end

function M:DisableActiveMsgBox()
    if self.autoMsgBox then
        self:StopDelayTimer()
        self.autoMsgBox:SetActive(false)
        SoundManager.StopAudioByType(SoundType.Voice)
    end
end

function M:DisableInterAccordingLevel(isClearLv)
    if self.cur_inter_level == nil then
        return false
    end
    --某个表情
    if self.cur_inter_level == EnumDefine.InterLevel.Expression then
        self:StopDelayTimer()
        self.autoMsgBox:SetActive(false)
        self.cur_inter_level = nil
        SoundManager.StopAudioByType(SoundType.Voice)
        SoundManager.StopAudioByType(SoundType.UI)
        self:ResetNormalSkin()
        return true
    end
    --某个动作
    if self.cur_inter_level == EnumDefine.InterLevel.Action then
        self:StopDelayTimer()
        if self.autoMsgBox then
            self.autoMsgBox:SetActive(false)
        end
        if isClearLv then
            self.cur_inter_level = nil
        end
        return true
    end
    --某个机制
    if self.cur_inter_level == EnumDefine.InterLevel.Mechanism then
        return true
    end
end

function M:SetInterLevel(lv)
    self.cur_inter_level = lv
end

function M:PlaySoundPopMsgBox(sound_name,subtitle,is_trigger_sound)
    if is_trigger_sound and subtitle == nil then
        subtitle = 0
    end
    if sound_name == nil then
        return
    end
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = SoundManager.PlayWithRole(self.role_id,self.skin_id,self.model, sound_name, SoundType.Voice)
    if self.autoMsgBox == nil then
        return
    end
    local notShowMsgFlag = self.playerModel:GetRoleNotShowMsgFlag()
    --禁用字幕
    if subtitle == 0 or notShowMsgFlag then
        self.autoMsgBox:SetActive(false)
        return
    end

    if len ~= nil then
        local str_key = CommonHelper.GetSoundContentName(self.role_id,self.skin_id,self.model,sound_name)
        local msg_content = i18NStr[str_key]
        local show_nick_name = self.playerModel:GetCurRoleRealName(self.skin_id,true)

        if msg_content then
            self.autoMsgBox:SetContent(msg_content)
            self.autoMsgBox:SetNickName(show_nick_name)
            self.autoMsgBox:SetActive(true)
        else
            self.autoMsgBox:SetContent("")
            self.autoMsgBox:SetActive(false)
        end
        self:StopDelayTimer()
        self.delay_timer = self.timerTable:Append(function()
            self.autoMsgBox:SetActive(false)
            self:ResetNormalSkin()
            self.cur_dalay_val = 0
            self.cur_inter_level = nil
        end,len + 1,1)
        self.cur_show_time = os.time()
        self.cur_dalay_val = len + 1
    end
end


function M:GetInterCfg(role_id,skin_id)
    local interact_config = Configuration.interact_config
    local skin_inter_cfg = interact_config[skin_id]
    local role_inter_cfg = interact_config[role_id]
    if skin_inter_cfg then
        return skin_inter_cfg
    else
        return role_inter_cfg
    end
end

function M:GetTriggerBodyPartAndConfig()

    local elemsBinder = self.elemsBinder
    local body_part = BodyPartType.Other 
    local screenPos = nil
    local event_name = nil
    local inter_cfg = self:GetInterCfg(self.role_id,self.skin_id)
    if inter_cfg == nil then
        return body_part,nil
    end
    local trigger_config = inter_cfg
    if self.is_mobile then
        if csharp.Input.touchCount <= 0 then
            return
        end
        screenPos = csharp.Input.GetTouch(0).position
    else
        screenPos = csharp.Input.mousePosition
    end
    screenPos.z = 0
    local world_pos = self.uiCamera:ScreenToWorldPoint(screenPos)
    local found_part = nil
    --获取点击的部位
    for k,cfg in pairs(trigger_config or {}) do
        --获取binder
        local aimBinder = nil
        if cfg.binder ~= "" and cfg.binder ~= DefaultBinder and elemsBinder then
            local go = elemsBinder[cfg.binder]
            if go then
                aimBinder = CommonHelper.GetUIElemBinder(go)
            end
        else
            aimBinder = elemsBinder
        end
        if aimBinder then
            for part_type,part_name in pairs(Body2Name or {}) do
                local ploy_cmp = aimBinder[part_name]
                if ploy_cmp then
                    if ploy_cmp:OverlapPoint(world_pos) then
                        body_part = part_type
                        found_part = true
                        break
                    end
                end
            end
            if found_part then
                break
            end
        end
    end
    return body_part,trigger_config
end

function M:ResetNormalSkin()
    
    local elemsBinder = self.elemsBinder
    if elemsBinder then
        local inter_cfg = self:GetInterCfg(self.role_id,self.skin_id)
        for k,cfg in pairs(inter_cfg or {}) do
            local aimBinder = nil
            if cfg.binder ~= "" and cfg.binder ~= DefaultBinder and elemsBinder then
                local go = elemsBinder[cfg.binder]
                if go and not FunctionUtil.IsNil(go) then
                    aimBinder = CommonHelper.GetUIElemBinder(go)
                end
            else
                aimBinder = elemsBinder 
            end
            if aimBinder then
                if aimBinder.skeleton then
                    self:SetSkin(aimBinder,self.skin_id,"Normal")
                end
            end
        end
    end
end

function M:SetSkin(aimBinder,skin_id,skinName,soundId)

    if skin_id == 1001203 and skinName ~= "Normal" then
        local track = aimBinder.skeleton.AnimationState:GetCurrent(0)
        local name = FunctionUtil.GetSpineAnimationName(track.Animation)
        local is_hei = string.match(name, "HEI")
        if is_hei then
            skinName = "HEI/"..skinName
        else
            skinName = "BAI/"..skinName
        end
    elseif skin_id == 1004104 then

        local strs = string.split(skinName,"#")
        self:SetSzSpSkin(aimBinder,strs[1],strs[2])
        return
    elseif skin_id == 1002107 then
        self:SetXczUrSkinState(aimBinder,skinName)
        return
    elseif skin_id == 1003604 then
        self:SetRobotSkinState(aimBinder,skinName,soundId)
        return
    elseif skin_id == 1003606 then
        local strs = string.split(skinName,"#")
        self:SetHzySpSkinState(aimBinder,strs[1],strs[2])
        return
    elseif skin_id == 1003406 then
        self:SetAierXiUrSkinState(aimBinder,skinName)
        return
    elseif skin_id == 1005005 then
        local strs = string.split(skinName,"#")
        self:SetCxlUrSkin(aimBinder,strs[1],strs[2])
        return
    elseif skin_id ~= 1005702 and self.role_id == EnumDefine.SpecialRole.MiXiao and self.model == 1 then
        skinName = "Normal"
    end

    aimBinder.skeleton.Skeleton:SetSkin(skinName)
    aimBinder.skeleton.Skeleton:SetSlotsToSetupPose()
end


function M:SetHzySpSkinState(elemsBinder,skin1,skin2)
    -- skin2 -- 机器人skin  
    skin1 = skin1 or "Normal"
    skin2 = skin2 or "Normal"
    local skinList = {}
    local skinList2 = {}
    table.insert(skinList,"HUIYAZI/"..skin1)
    table.insert(skinList,"JIQIREN/"..skin2)

    table.insert(skinList2,"HUIYAZI/"..skin1)
    table.insert(skinList2,"JIQIREN/"..skin2)

    local skeletonGraphic = elemsBinder.skeleton
    local skins = FunctionUtil.GetSpineSkins(skeletonGraphic.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    skeletonGraphic.Skeleton:SetSkin(mult_skin)
    skeletonGraphic.Skeleton:SetToSetupPose()

    local skeletonGraphic2 = elemsBinder.texieSkeleton
    if skeletonGraphic2 then
        local skins2 = FunctionUtil.GetSpineSkins(skeletonGraphic2.SkeletonData,skinList2)
        local mult_skin2 = FunctionUtil.CreateMultSkins("mult_skin",skins2)
        skeletonGraphic2.Skeleton:SetSkin(mult_skin2)
        skeletonGraphic2.Skeleton:SetToSetupPose()
    end
end

function M:SetRobotSkinState(elemsBinder,normalSkinName,soundId,aimRobotSkin)
    normalSkinName = normalSkinName or "Normal"
    local robotSkin
    if normalSkinName == "Normal" or soundId == nil then
        robotSkin = "JIQIREN/Normal"
    else
        soundId = tostring(soundId)
        robotSkin = RobotSkin[soundId]
        if robotSkin == nil then
            robotSkin = "JIQIREN/Normal"
        end
    end
    if aimRobotSkin then
        robotSkin = aimRobotSkin
    end
    --设置待机状态
    local skinList = {}
    table.insert(skinList,normalSkinName)
    table.insert(skinList,robotSkin)
    local skeletonGraphic = elemsBinder.skeleton
    local skins = FunctionUtil.GetSpineSkins(skeletonGraphic.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    skeletonGraphic.Skeleton:SetSkin(mult_skin)
    skeletonGraphic.Skeleton:SetToSetupPose()
end

function M:SetXczUrSkinState(elemsBinder,normalSkinName)
    normalSkinName = normalSkinName or "Normal"
    --设置待机状态
    local tieShowValue = csharp.PlayerPrefs.GetInt(PrefsKey.tieShow, 1)
    local collarShowValue = csharp.PlayerPrefs.GetInt(PrefsKey.collarShow, 1)
    local shoeShowValue = csharp.PlayerPrefs.GetInt(PrefsKey.shoeShow, 1)
    local skinList = {}
    table.insert(skinList,normalSkinName)
    if tieShowValue == 1 then
        table.insert(skinList,"ZHUANGSHI/YIFU")
    end
    if collarShowValue == 1 then
        table.insert(skinList,"ZHUANGSHI/WAZI")
    end
    if shoeShowValue == 1 then
        table.insert(skinList,"ZHUANGSHI/XIEZI")
    end

    local skeletonGraphic = elemsBinder.skeleton
    local skins = FunctionUtil.GetSpineSkins(skeletonGraphic.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    skeletonGraphic.Skeleton:SetSkin(mult_skin)
    skeletonGraphic.Skeleton:SetToSetupPose()
end

function M:SetCxlUrSkin(elemsBinder,state1Skin,state2Skin)

    state1Skin = state1Skin or "Normal"
    state2Skin = state2Skin or "Normal"
    if elemsBinder.go.activeSelf then
       --状态1 
       elemsBinder.skeleton.Skeleton:SetSkin(state1Skin)
       elemsBinder.skeleton.Skeleton:SetToSetupPose()
    else
        if self.parent.cxlURInteractive then
            if not self.parent.cxlURInteractive:GetIsWake() then
                return
            end
        end
        elemsBinder.skeleton2.Skeleton:SetSkin(state2Skin)
        elemsBinder.skeleton2.Skeleton:SetToSetupPose()
    end
end

function M:SetSzSpSkin(elemsBinder,heiSkin,baiSkin)
    heiSkin = heiSkin or "Normal"
    baiSkin = baiSkin or "Normal"
    local skinList = {}
    table.insert(skinList,"heizi/"..heiSkin)
    table.insert(skinList,"baizi/"..baiSkin)
    local skeletonGraphic = elemsBinder.skeleton
    local skins = FunctionUtil.GetSpineSkins(skeletonGraphic.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    skeletonGraphic.Skeleton:SetSkin(mult_skin)
    skeletonGraphic.Skeleton:SetToSetupPose()
end

function M:SetAierXiUrSkinState(elemsBinder,normalSkinName)
    normalSkinName = normalSkinName or "Normal"
    local skinList = {}
    table.insert(skinList,normalSkinName)
    local base_name = "fuzhuang/fuzhuang1"
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.aierxi_ur_skin_state, 1)
    if state == 2 then
        base_name = "fuzhuang/fuzhunag2"
    end
    table.insert(skinList,base_name)
    local skeletonGraphic = elemsBinder.skeleton
    local skins = FunctionUtil.GetSpineSkins(skeletonGraphic.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    skeletonGraphic.Skeleton:SetSkin(mult_skin)
    skeletonGraphic.Skeleton:SetToSetupPose()
end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
    self.cur_dalay_val = 0 
end

function M:Reset()
    self.elemsBinder = nil
    self.play_sound_idx = 0
    self.go = nil
    self.cur_inter_level = nil
end

function M:SetSkinGameState(state)
    self.skin_game_playing = state

end

function M:TriggerMechanism(skin_id,roleGo)
    if skin_id == 1002107 then --小仓奏UR皮切换状态
        --如果此皮肤还在动作机制，那么忽略
        if self.cur_inter_level == EnumDefine.InterLevel.Action or self.cur_inter_level == EnumDefine.InterLevel.Mechanism then
            return
        end
        --触发游戏机制
        Event.Brocast(InternalEvt.skin_change_state,true)
        UIHelper.ShowView(UIViewDef.KoKuraURChange,roleGo)
    end
end

function M:TriggerSkinGame(skin_id,elemsBinder,body_part)
    if skin_id == 1001405 then
        if self.skin_game_playing == false then
            --触发游戏机制
            Event.Brocast(InternalEvt.skin_game_trigger,true,skin_id)
            UIHelper.ShowView(UIViewDef.SkinYdxGame,elemsBinder)
            self.skin_game_playing = true
        end
    elseif skin_id == 1003504 then
        if self.skin_game_playing == false then
            --触发游戏机制
            Event.Brocast(InternalEvt.skin_game_trigger_ruyuesp)
            self.skin_game_playing = true
        end
    elseif skin_id == 1001203 then
        if self.skin_game_playing == false then
            Event.Brocast(InternalEvt.skin_game_trigger_vamsp,true,skin_id)
            self.skin_game_playing = true
        end
    elseif skin_id == 1002107 then
        if self.skin_game_playing == false then
            local isShow = UIHelper.IsViewShow(UIViewDef.Matching)
            if not isShow then
                --触发游戏机制
                Event.Brocast(InternalEvt.skin_change_state,true)
                UIHelper.ShowView(UIViewDef.KoKuraURGame,elemsBinder)
                self.skin_game_playing = true
            end
        end

    elseif skin_id == 1002304 then
        if self.skin_game_playing == false then
            local isShow = UIHelper.IsViewShow(UIViewDef.Matching)
            if not isShow then
                --触发游戏机制
                Event.Brocast(InternalEvt.skin_game_trigger_yc,skin_id,body_part)
                self.skin_game_playing = true
            end
        end
    elseif skin_id == 1003004 then
        if self.skin_game_playing == false then
            if self.skin_game_playing == false then
                local isShow = UIHelper.IsViewShow(UIViewDef.Matching)
                if not isShow then
                    Event.Brocast(InternalEvt.skin_game_trigger_fjsp,true,skin_id)
                    self.skin_game_playing = true
                end
            end
        end
    elseif skin_id == 1001604 then
        if self.skin_game_playing == false then
            self.skin_game_playing = true
            Event.Brocast(InternalEvt.skin_game_trigger_jglsp,skin_id,body_part)
        end
    elseif skin_id == 1005002 then
        if self.skin_game_playing == false then
            self.skin_game_playing = true
            Event.Brocast(InternalEvt.skin_game_trigger_cxlinsp,skin_id,body_part)
        end

    elseif skin_id == 1005003 then
        if self.skin_game_playing == false then
            Event.Brocast(InternalEvt.skin_game_trigger_cxlintt,skin_id,body_part)
        end
    end
end

function M:TriggerAnimationTimeLine(skin_id,idx,elemsBinder)
    if skin_id == 1001203 then
        Event.Brocast(InternalEvt.skin_game_trigger_vam_timeline,skin_id,idx)
    end
end

function M:GetBubbleInfo()
    local msg = self.autoMsgBox:GetContent()
    local nick_name = self.autoMsgBox:GetNickName()
    local data = {
        left_time = self.cur_dalay_val - (os.time() - self.cur_show_time),
        content = msg,
        nick_name = nick_name,
    }
    return data
end

function M:SetBubbleInfo(data)
    self.cur_inter_level = EnumDefine.InterLevel.Expression
    if data.content ~= "" then
        self.autoMsgBox:SetActive(true)
    end
    self.autoMsgBox:SetContent(data.content)
    self.autoMsgBox:SetNickName(data.nick_name)
    self:StopDelayTimer()
    self.delay_timer = self.timerTable:Append(function()
        self.autoMsgBox:SetActive(false)
        self:ResetNormalSkin()
        self.cur_dalay_val = 0
        self.cur_inter_level = nil
    end,data.left_time,1)    
end


function M:Destroy()
    self:StopDelayTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end


return M
