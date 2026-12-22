local M = class()
local SayDialogCmp        = require "UIView/KindFungus/SayDialogCmp"
local OptionsDialogCmp    = require "UIView/KindFungus/OptionsDialogCmp"
local StageCmp            = require "UIView/KindFungus/StageCmp"
local LocationDialogCmp   = require "UIView/KindFungus/LocationDialogCmp"
local ChapterDialog       = require "UIView/KindFungus/ChapterDialog"
local Photographer        = require "UIView/KindFungus/Photographer"
local SoundDesigner       = require "UIView/KindFungus/SoundDesigner"
local ActorMgr            = require "UIView/KindFungus/ActorMgr"
local EffectMaster        = require "UIView/KindFungus/EffectMaster"
local VideoPlayer         = require "UIView/KindFungus/VideoPlayer"
local ObjMgr              = require "UIView/KindFungus/ObjectMgr"
local PhoneEnter          = require "UIView/KindFungus/PhoneEnter"
local Phone               = require "UIView/KindFungus/Phone"

--instane:导演

function M:ctor(go,uiResLoaderCmptCache,prefabLoader,parent)
    self.model                = 0     --调试模式才能用上
    self.i18Cfg               = {}    --调试默认用的多语言配置
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.prefabLoader         = prefabLoader
    self.directorBinder       = CommonHelper.GetUIElemBinder(go)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.parent               = parent
    self.story_config         = nil
    self.stageCmp             = nil
    self.optionsDialogCmp     = nil
    self.locationDialogCmp    = nil
    self.sayDialogCmp         = nil
    self.chapterDialog        = nil
    self.playing_story        = nil
    self.photographer         = nil
    self.soundDesigner        = nil
    self.actorMgr             = nil
    self.effectMaster         = nil
    self.videoPlayer          = nil
    self.objMgr               = nil
    self.storyCtrl            = nil
    self.set_ui_display       = nil
    self.is_commend_waiting   = false --等待命令完成
    self.is_auto_play         = false --自动播放
    self.start_delay          = false --开始延时
    self.is_printing_text     = false --正在打字
    self.is_fouce_print       = false --强制等待打字完成
    self.commend_wait_time    = 0
    self.cal_commend_time     = 0
    self.playing_idx          = 0
    self.delay_time           = 0
    self.cal_delay_time       = 0
    self.actors               = {} --演员列表
    self.delay_commends       = {}
    self.ald_say_list         = {}
    self.skip_runing_block    = nil
    self.phoneEnter           = nil
    self.phone                = nil
    self.phone_cfg            = nil
    self.resPath              = {AudioPath = "summerLive",  ImgPath = "UnpackSpr",  EffectPath = "summerLive" , Particle = "Effect",Video = "Effect"}
    self:Init()
    self:InitEvent()
end

function M:Init()
    local directorBinder   = self.directorBinder
    self.stageCmp          = StageCmp.new(directorBinder.stageNode)
    self.optionsDialogCmp  = OptionsDialogCmp.new(directorBinder.optionsNode,self)
    self.locationDialogCmp = LocationDialogCmp.new(directorBinder.transitionNode)
    self.sayDialogCmp      = SayDialogCmp.new(directorBinder.sayNode,self,self.uiResLoaderCmptCache)
    self.chapterDialog     = ChapterDialog.new(directorBinder.chapterNode)
    self.actorMgr          = ActorMgr.new(directorBinder.actorNode,self)
    self.objMgr            = ObjMgr.new(directorBinder.actorNode,self)
    self.photographer      = Photographer.new(directorBinder.photographerNode,self)
    self.soundDesigner     = SoundDesigner.new(directorBinder.soundDesigner,self)
    self.effectMaster      = EffectMaster.new(directorBinder.effectMasterNodeAfter,directorBinder.effectMasterNodeBefore,self)
    self.videoPlayer       = VideoPlayer.new(directorBinder.videoNode,self)
    self.phoneEnter        = PhoneEnter.new(directorBinder.phoneNode,self)
end

function M:InitEvent()
    local directorBinder = self.directorBinder
    UITools.AddSelfClickHandle(self, directorBinder.ctrlMask, self.OnClickCtrlMask)
    UpdateBeat:Add(self.OnUpdate, self)
end

--设置控制器
function M:SetStoryCtrl(ctrl_ins)
    self.storyCtrl = ctrl_ins
end

function M:GetStoryCfg()
    return self.story_config
end

function M:SetStory(story_config)
    --copy
    story_config = TableUtil.CloneTable(story_config)
    self.story_config = story_config
    local cfg = TableUtil.CloneTable(story_config.Actors)
    self.actorMgr:SetActorCfg(cfg)

    local objs = TableUtil.CloneTable(story_config.Objects)
    self.objMgr:SetObjCfg(objs)
    self.phone_cfg = story_config.Phone

    --初始化全局路径
    if story_config.GlobalPath then
        local rscfg =  story_config.GlobalPath 
        if rscfg.AudioPath and rscfg.AudioPath ~= "" then
            self.resPath.AudioPath = rscfg.AudioPath
        end
        if rscfg.ImgPath and rscfg.ImgPath ~= "" then
            self.resPath.ImgPath = rscfg.ImgPath
        end
        if rscfg.EffectPath and rscfg.EffectPath ~= "" then
            self.resPath.EffectPath = rscfg.EffectPath
        end
        if rscfg.ParticlePath and rscfg.ParticlePath ~= "" then
            self.resPath.Particle = rscfg.ParticlePath
        end
        if rscfg.VideoPath and rscfg.VideoPath ~= "" then
            self.resPath.Video = rscfg.VideoPath
        end
     end
end

function M:GetResPath()
    return self.resPath
end

function M:Action()
    --开始表演
    self:PlayStoryOneByOne()    
end

function M:SetI18Cfg(cfg)
    self.model = 1
    self.i18Cfg = cfg
end

function M:GetI18NStr(key)
    if self.model == 1 then
        return self.i18Cfg[key]
    end
    return i18NStr[key]
end

function M:PlayStoryOneByOne()
    if self.playing_story == nil then
        local story_config = self.story_config
        self.playing_story = story_config["StoryStart"]
    end
    self.playing_idx = self.playing_idx + 1 
    local cur_story_item = self.playing_story[self.playing_idx]
    if cur_story_item then
        if cur_story_item.jump then --跳到别的Block
            local jump_block = cur_story_item.jump
            local jump_story = self.story_config[jump_block]
            self.playing_story = jump_story or {}
            self.playing_idx = 0
            self:PlayStoryOneByOne() 
        elseif cur_story_item.menu then  --选项
            self.is_auto_play = false
            self:RefreshBtnState()
            self:ShowOptionsMenu(cur_story_item.menu,cur_story_item)
        elseif cur_story_item.commends and cur_story_item.say == nil then
            self:RunCommends(cur_story_item)
            -- --单独只是指令的话
        else
            --这里有say
            if cur_story_item.commends then
                self:RunCommends(cur_story_item)
            else
                --没有任何指令，单纯对话
                self.is_commend_waiting = false
            end
            self:RunOneCommendItem(cur_story_item)
            self:PushAldStoryList(cur_story_item)
        end
    else
       self:CallEnd()
    end
end

function M:CallEnd()
    if self.is_auto_play then
        self.is_auto_play = false
        self:RefreshBtnState()
        self.storyCtrl:CallEnd()
    else
        self.storyCtrl:CallEnd()
    end
end

function M:GetIsAutoPlay()
    return self.is_auto_play
end

function M:SetAutoPlay(auto_play)
    self.is_auto_play = auto_play
    if self.is_auto_play then
        local is_wait_select = self.optionsDialogCmp:GetIsWaittingSelect()
        if (not self.is_commend_waiting) and (not self.is_printing_text) and (not is_wait_select) and (not self.start_delay) then --如果没有正在播放，且没有选项
            self:PlayStoryOneByOne()
        end
    end
    self:RefreshBtnState()
end

function M:OnClickCtrlMask()

    if self.is_fouce_print then
        return
    end

    --如果正在播视频
    if self.videoPlayer:GetIsPlayingVideo() then
        if not self.videoPlayer:GetCanSkip() then
            return
        else
            self.videoPlayer:Play(nil)
        end
    end

    --是否展示UI
    if self.storyCtrl:CanActiveUI() then
        self.storyCtrl:OnClickUI()
        return
    else
        self.storyCtrl:DisPlayExMenu()
    end
    
    --延遲階段
    if self.start_delay then
        return
    end

    if self.is_auto_play then
        self.is_auto_play = false
        self:RefreshBtnState()
        return
    end

    --正在逐字出现
    if self.is_printing_text then
        self.sayDialogCmp:StopPrintTextCor()
        self.sayDialogCmp:SetContentDone()
        self.is_printing_text = false
    else
        self:PlayStoryOneByOne()
    end

end

function M:SetPrintIngText(flag)
    self.is_printing_text = flag
end

function M:SetFoucePrint(flag)
    self.is_fouce_print = flag
end

function M:ShowOptionsMenu(menu_cfg,menu_item)
    self.optionsDialogCmp:SetOptions(menu_cfg,menu_item)
end

function M:SelectOptions(option)
    local story_config = self.story_config
    self.playing_idx = 0
    self.playing_story = story_config[option.jump]
    self:PlayStoryOneByOne()
end

function M:RefreshBtnState()
    self.storyCtrl:RefreshAutoDisplay()
end

function M:PushAldStoryList(item)
    local actor_cfg = {}
    if item.role then
        local actor = self.actorMgr:GetOrCreateActor(item.role)
        if actor then 
            actor_cfg = actor:GetActorCfg()
        end
    end

    local new_item = {
        story_cfg = item,
        actor_cfg = actor_cfg
    }
    table.insert(self.ald_say_list,new_item)
end

function M:GetAldStoryList()
    return self.ald_say_list
end

function M:PrintDone()
    self.is_fouce_print = false
    if self.is_auto_play then
        if not self.is_commend_waiting and (not self.start_delay) then
            self:PlayStoryOneByOne()
        end
    end
end

--执行指令
function M:RunCommends(cfg)
    if cfg == nil or cfg.commends == nil then
        return 
    end
    self.delay_commends = {}
    local start_delay = false
    local all_times = {}
    local wait_time = 0
    for _, commend in pairs(cfg.commends) do
        if start_delay then
            table.insert(self.delay_commends,commend)
        else
            start_delay,all_times = self:RunOneCommendItem(commend)
            for k,t in pairs(all_times or {}) do
                if t >= wait_time then
                    wait_time = t
                end
            end
        end
    end
    --一共需要的等待时间（最长计）
    if self.is_auto_play then  
        wait_time = wait_time + 0.8 + 1
        self.commend_wait_time = wait_time
        self.is_commend_waiting = true
        self.cal_commend_time = 0
    end
end

function M:OnUpdate()
    if self.is_commend_waiting then
        self.cal_commend_time = self.cal_commend_time + Time.deltaTime
        if self.cal_commend_time >= self.commend_wait_time then
           self.is_commend_waiting = false
           if not self.is_printing_text and self.is_auto_play then
               self:PlayStoryOneByOne()
           end
        end
    end
    --延迟
    if self.start_delay then
        self.cal_delay_time = self.cal_delay_time + Time.deltaTime
        if self.cal_delay_time >= self.delay_time then
            self.start_delay = false
            self.delay_time = 0
            self:DelayCall()
        end 
    end
end

function M:RunOneCommendItem(commend)

    --各个流程的时间
    local times = {}
    if commend == nil then
        return false,times
    end
    --延迟(延迟触发)
    if commend.delay then
        local time = commend.delay
        if time > 0 then
            self.start_delay = true
            --后面的东西，需要等待这个延迟完成，才能继续下去
            self.delay_time = time
            self.cal_delay_time = 0
            table.insert(times,time)
            return true,times
        end
    end

    --设置对话弹窗
    if commend.setSayDialog then
        self.sayDialogCmp:SetSayDialog(commend.setSayDialog)
    end

    --设置选项弹窗
    if commend.setOptionsDialog then
        self.optionsDialogCmp:setOptionsDialog(commend.setOptionsDialog)
    end

    --设置transitionDialog
    if commend.setLocationDialog then
        self.locationDialogCmp:SetLocationDialog(commend.setTransitionDialog)
    end

    --设置章节开始弹窗
    if commend.setChapterDialog then
        self.chapterDialog:setChapterDialog(commend.setChapterDialog)
    end

    --设置舞台
    if commend.setStage then
        self.stageCmp:SetStage(commend.setStage)
    end

    --清空对话框
    if commend.cleanSay then
        self.sayDialogCmp:Clean()
    end

    --运镜
    if commend.shot then
        local cfgs = {}
        local time = 0
        for k,cfg in pairs(commend.shot or {}) do
            local new_item = {
                path = cfg.path,
                type = cfg.type,
                time = cfg.time or 1,
                focal = cfg.focal
            }
            table.insert(cfgs,new_item)
            time = time + new_item.time
        end
        table.insert(times,time)
        self.photographer:ShotTo(cfgs)
    end

    --角色声音
    local voice_time = 0
    if commend.roleVoice then
        local actor = self.actorMgr:GetOrCreateActor(commend.role)
        if actor then
            voice_time = actor:PlayVoice(commend.roleVoice)
            table.insert(times,voice_time)
        end
    end

    --修改名字
    if commend.sayRoleName then
        if commend.role then
            local actor = self.actorMgr:GetOrCreateActor(commend.role)
            if actor then
                actor:SetName(self:GetI18NStr(commend.sayRoleName))
            end
        end
    end

    --说话
    if commend.say then
        --connect 是否衔接上一句话
        --printSpeed 打字机速度 默认 0.02
        local actor = self.actorMgr:GetOrCreateActor(commend.role)
        if actor then
            --自动控制
            if commend.gray == nil or commend.gray == "normal" then
                self.actorMgr:SetHightLightByRole(actor.role)
            elseif commend.gray == "all" then
                self.actorMgr:SetHightLightByRole(-1)
            elseif commend.gray == "none" then
                self.actorMgr:SetHightLightByRole(-2)
            end
            local content_str = self:GetI18NStr(commend.say)
            --昵称注入
            if commend.nameInject then
                local nick_name = self.playerModel:GetNickName()
                content_str = string.format(content_str,nick_name)
            end
            self.sayDialogCmp:Say(actor,content_str,commend.print,voice_time,commend.connect,commend.printSpeed)
            actor:PopTop()
        end
    end

    --設置字體大小
    if commend.fontSize then
        self.sayDialogCmp:SetFontSize(commend.fontSize)
    end

    --对话框显示与否
    if commend.sayDisplay ~= nil then
        self.sayDialogCmp:SetActive(commend.sayDisplay)
    end

    --UI显示与否
    if commend.uiDisplay ~= nil then
        self.storyCtrl:UIDisplay(commend.uiDisplay)
    end

    --章节标题设置
    if commend.titleDisplay ~= nil then
        local title_key = self.story_config.title or ""
        local chapter_name = self:GetI18NStr(title_key)
        self.chapterDialog:SetChapter(chapter_name)
        self.chapterDialog:SetActive(commend.titleDisplay)
    end

    --相机抖动
    if commend.cameraShake then
        local time = commend.time or 1
        table.insert(times,time)
        self.photographer:Shake(commend.count,time)
    end

    --bgm暂停
    if commend.pauseBgm then   
        local time = commend.time or 1.5
        table.insert(times,time)
        local gradually = commend.gradually
        if gradually == nil then
            gradually = true
        end
        self.soundDesigner:PauseBGM(true,gradually,time)
    end

    --bgm继续
    if commend.resumeBgm then    
        local time = commend.time or 1.5
        table.insert(times,time)
        local gradually = commend.gradually
        if gradually == nil then
            gradually = true
        end
        self.soundDesigner:PauseBGM(false,gradually,time)
    end

    --bgm播放
    if commend.bgm then
        local time = commend.time or 1.5
        local path = commend.resPath or self.resPath.AudioPath
        table.insert(times,time)
        local gradually = commend.gradually
        if gradually == nil then
            gradually = true
        end
        local autoPlay = commend.autoPlay
        if autoPlay == nil then
            autoPlay = true
        end

        local loopStart = commend.loopStart or 0
        local loopEnd   = commend.loopEnd or 0
        self.soundDesigner:PlayBGM(path,commend.bgm,autoPlay,gradually,time,loopStart,loopEnd) 
    end

    --播放音效
    if commend.soundEffect then
        local path = commend.resPath or self.resPath.EffectPath
        self.soundDesigner:PlayEffect(path,commend.soundEffect)
    end

    --停止环境音效
    if commend.silentAmb then
        self.soundDesigner:StopEffect()
        self.soundDesigner:StopBGM()
    end

    --停止人声
    if commend.silentRole then
        local role = commend.role
        if role then
            local actor = self.actorMgr:GetOrCreateActor(role)
            actor:StopVoice()
        else
            self.actorMgr:StopAllActorVoice()
        end
    end

    --停止一切声音
    if commend.silentAll then
        self.soundDesigner:StopEffect()
        self.soundDesigner:StopBGM()
        self.actorMgr:StopAllActorVoice()
    end
    
    --背景
    if commend.scene then
        local path = commend.resPath or self.resPath.ImgPath
        local bg_spr = nil
        if commend.scene == "black" or commend.scene == "" then
            bg_spr = self:LoadSpr("StoryInterpretation","blackimage")
        else
            bg_spr = self:LoadSpr(path,commend.scene)
        end
        if bg_spr then
            local time = commend.time or 2
            table.insert(times,time)
            self.stageCmp:SetStageBG(bg_spr,time,commend.transition)
        end
        --所有角色 roleOut(默认开启)
        if commend.roleOut ~= false then
            local time = commend.time or 2
            self.actorMgr:RoleOut(time / 2 )
        end
    end

    --设置遮罩颜色
    if commend.viewColor then
        local color = commend.viewColor
        self.parent.uiElemsBinder.mask.color = Color.New(color[1] / 255,color[2] / 255,color[3] / 255,color[4] or 1)
    end

    --场景颜色
    if commend.sceneColor then
        local color = commend.sceneColor
        local show_color = Color.New(color[1] / 255,color[2] / 255,color[3] / 255,color[4] or 1)
        self.stageCmp:SetStageColor(show_color)
    end

    --简单图片滤镜
    if commend.filter then
        local path = commend.resPath or self.resPath.ImgPath
        local layer = commend.layer
        local res_name = commend.filter
        local time = commend.time or 0 
        local set_color = commend.color
        if layer and res_name then
            local bg_spr = self:LoadSpr(path,res_name)
            local color = Color.New(1,1,1,1) 
            if commend.color then
                color = Color.New(commend.color[1] / 255,commend.color[2] / 255,commend.color[3] / 255,commend.color[4] or 1)
            end
            self.effectMaster:Filter(layer,bg_spr,time,color,res_name,set_color)
        else
            self.effectMaster:Filter(layer,nil,time,nil,res_name,set_color)
        end
        table.insert(times,time)
    end

    --粒子创建
    if commend.particle then
        local path = commend.resPath or self.resPath.Particle
        local layer = commend.layer
        local pa_name = commend.particle
        if layer and pa_name then
            local time = commend.time or 0
            local pos = commend.pos
            local w_pos = nil
            if pos then
                 w_pos = self.photographer:GetVrGridPos(pos)
            end
            local pa_prfab = self.prefabLoader:Load(path,pa_name)
            self.effectMaster:Particle(layer,pa_prfab,w_pos)
            table.insert(times,time)
        else
            self.effectMaster:Particle(nil)
        end
    end

    --视频
    if commend.video then
        local src_name = commend.video
        local time = commend.time
        local can_skip = commend.can_skip 
        if can_skip == nil then
            can_skip = false
        end
        if src_name then
            local path = commend.resPath or self.resPath.Video
            local vi_prfab = self.prefabLoader:Load(path,src_name)
            local v_time = self.videoPlayer:Play(vi_prfab,can_skip,time)
            table.insert(times,v_time)
        else
            self.videoPlayer:Play(nil)
        end
    end

    --场景
    if commend.locationDisplay ~= nil then
        if commend.locationDisplay == false then
            self.locationDialogCmp:ActiveTransition(commend.locationDisplay,"")
        else
            local location_str = self:GetI18NStr(commend.text)  or ""
            self.locationDialogCmp:ActiveTransition(commend.locationDisplay,location_str)
        end
    end

    --人物抖动
    if commend.action then
        local actor = nil
        if commend.role then
           actor = self.actorMgr:GetOrCreateActor(commend.role)
        elseif commend.object then
            actor = self.objMgr:GetOrCreateObj(commend.object)
        end

        if actor then
            local count = commend.count or 1
            local time = commend.time
            if commend.action == "shake" then
                time = time or 0.3
                actor:Shake(count,time)
            elseif commend.action == "jump" then
                time = time or 0.3
                actor:Jump(count,time)
            elseif commend.action == "squat" then
                time = time or 0.3
                actor:Squat(count,time)
            end
            table.insert(times,time)
        end
    end
    
    --角色表情
    if commend.state then
        --表情
        local actor = self.actorMgr:GetOrCreateActor(commend.role)
        if actor then
            actor:SetState(commend.state)
        end
    end

    if commend.subState then
        local actor = self.actorMgr:GetOrCreateActor(commend.role)
        if actor then
            actor:SetExState(commend.subState)
        end
    end

    --混合表情
    if commend.multState then
        local actor = self.actorMgr:GetOrCreateActor(commend.role)
        if actor then
            actor:SetMultState(commend.multState.role,commend.multState.robot)
        end
    end

    --角色情绪
    if commend.bubble then        
        local actor = self.actorMgr:GetOrCreateActor(commend.role)
        if actor then
            actor:SetBubble(commend.bubble)
        end
    end

    if commend.animation then
        local actor = self.actorMgr:GetOrCreateActor(commend.role)
        if actor then
            local loop = true
            if commend.loop ~= nil then
                loop = commend.loop
            end
            actor:SetAnimation(commend.animation,loop)
        end
    end

    --角色移动
    if commend.move then

        local actor = nil
        if commend.role then
           actor = self.actorMgr:GetOrCreateActor(commend.role)
        elseif commend.object then
            actor = self.objMgr:GetOrCreateObj(commend.object)
        end
    
        if actor then
            local effect = commend.effect
            local pos = self.stageCmp:GetPos(commend.move)
            local time = commend.time 
            if effect == "jump" then
                time = time or 0.5
                actor:JumpTo(pos,time)
            elseif effect == "rush" then
                time = time or 0.5
                actor:RushTo(pos,time)
            elseif effect == "run" then
                time = time or 0.5
                actor:RunTo(pos,time)
            else
                time = time or 0.5
                actor:MoveTo(pos,time)
            end
            table.insert(times,time)
        end
    end

    --角色翻转
    if commend.flipX then

        local actor = nil
        if commend.role then
           actor = self.actorMgr:GetOrCreateActor(commend.role)
        elseif commend.object then
            actor = self.objMgr:GetOrCreateObj(commend.object)
        end
        if actor then
            actor:FlipX(commend.flipX)
        end
    end

    --角色渐入
    if commend.fadeIn then
        local actor = nil
        if commend.role then
           actor = self.actorMgr:GetOrCreateActor(commend.role)
        elseif commend.object then
            actor = self.objMgr:GetOrCreateObj(commend.object)
        end
        if actor then
            local pos = self.stageCmp:GetPos(commend.fadePos or "")
            local time = commend.fadeIn or 0
            actor:FadeIn(pos,time)
            table.insert(times,time)
        end
    end

    --角色渐出
    if commend.fadeOut then
        local actor = nil
        if commend.role then
           actor = self.actorMgr:GetOrCreateActor(commend.role)
        elseif commend.object then
            actor = self.objMgr:GetOrCreateObj(commend.object)
        end
        if actor then
            local time = commend.fadeOut or 0
            actor:FadeOut(time)
            table.insert(times,time)
        end
    end

    --播放动画
    if commend.playAnim then
        local obj = self.objMgr:GetOrCreateObj(commend.object)
        if obj then
            obj:PlayAnim(commend.playAnim)
            local time = commend.time or 1
            table.insert(times,time)
        end
    end

    --激活什么
    if commend.show then
        local obj = self.objMgr:GetOrCreateObj(commend.object)
        if obj then
            obj:SetActive(commend.show,true)
        end
    end

    --反激活什么
    if commend.hide then
        local obj = self.objMgr:GetOrCreateObj(commend.object)
        if obj then
            obj:SetActive(commend.hide,false)
        end
    end

    --抛出事件
    if commend.fire then
        Event.Brocast(InternalEvt.story_fire_event,self.story_config.chapter_id,commend.fire)
    end

    --埋点
    if commend.log then

    end

    --跳过 start
    if commend.skipTo ~= nil and commend.skipTo ~= "" and commend.skipTo ~= "none" then
        self.skip_runing_block = commend.skipTo
    end

    --跳过 end
    if commend.skipTo ~= nil and (commend.skipTo == "" or  commend.skipTo == "none") then
        self.skip_runing_block = nil
    end

    ---------------------------------------------------------------------------------------------------------------
    --非通用，4周年相关

    --手机按钮 phoneBtnDisplay
    if commend.phoneBtnDisplay ~= nil then
        self.phoneEnter:SetActive(commend.phoneBtnDisplay)
    end

    --手机是否弹出
    if commend.phonePopup ~= nil then
        if self.phone == nil then
            self:InitPhone()
        end
        self.phone:PopUp(commend.phonePopup)
    end

    --手机是否激活
    if commend.phoneActive ~= nil then
        if self.phone == nil then
            self:InitPhone()    
        end
        self.phone:SetActive(commend.phoneActive)
    end

    --展示界面
    if commend.phoneView then
        if self.phone == nil then
            self:InitPhone()
        end
        self.phone:ShowPage(commend.phoneView,commend.accountID,commend.link)
    end

    if commend.phoneOffset then
        --手机偏移
        if self.phone == nil then
            self:InitPhone()
        end
        self.phone:SetOffset(commend.phoneOffset)
    end

    --页面是否可以关闭
    if commend.phonePageBack ~= nil then
        if self.phone == nil then
            self:InitPhone()
        end     
        self.phone:SetPageCanClose(commend.phonePageBack)
    end

    --手机是否可以关闭
    if commend.phoneClose ~= nil then
        if self.phone == nil then
            self:InitPhone()
        end     
        self.phone:SetPhoneCanClose(commend.phoneClose)
    end
    ---------------------------------------------------------------------------------------------------------------
    return false,times
end

function M:InitPhone()
    if self.phone == nil then
        local directorBinder = self.directorBinder
        local pf = self.prefabLoader:Load(EResType.StoryRole, "PhoneObject")
        local phoneObj = FunctionUtil.newObject(pf,self.go.transform)
        self.phone = Phone.new(phoneObj,self,self.uiResLoaderCmptCache)
        self.phone:SetAdCfg(self.phone_cfg)
        self.phone:SetLowContainer(directorBinder.phoneLevel1)
        self.phone:SetHighContainer(directorBinder.phoneLevel2)
        self.phone:SetActive(false)
    end
end

--be call
function M:ShowPhone()
    if self.phone == nil then
        self:InitPhone()
    end
    self.phone:SetActive(true)
end

function M:DelayCall()
    --延迟完毕后，继续执行后面的东西
    if self.delay_commends and #self.delay_commends > 0 then
        self:RunCommends({commends = self.delay_commends})
    else
        self:PlayStoryOneByOne()
    end
end

--运行到 skip end
function M:RunCommendsToSkipEnd()
    local is_wait_select = self.optionsDialogCmp:GetIsWaittingSelect()
    if is_wait_select then
        return
    end
    self:SelectOptions({jump = self.skip_runing_block})
end

function M:GenGrids()
    self.photographer:TryGenGrids()
end

function M:SetSayDialogDisplay(flag)
    local directorBinder = self.directorBinder
    directorBinder.sayNode:SetActive(flag)
end

function M:Destroy()
    self.delay_commends = nil
    UpdateBeat:Remove(self.OnUpdate, self)
    self.sayDialogCmp:Destroy()
    self.soundDesigner:Destroy()
    self.actorMgr:Destroy()
    self.effectMaster:Destroy()
    self.videoPlayer:Destroy()
    self.objMgr:Destroy()
    self.phoneEnter:Destroy()
    if self.phone then
        self.phone:Destroy()
    end
end

function M:LoadSpr(path,name)
    if path == nil then
        return
    end
    local res = string.split(path,"/")
    local path = res[#res]
    local bg_spr = nil
    if #res > 1 then
        bg_spr =  csharp.ResourceMgr:LoadSprite(path, name, true)
    else
        bg_spr = self.uiResLoaderCmptCache:LoadAtlasSpr(path,name)
    end
    return bg_spr
end

return M