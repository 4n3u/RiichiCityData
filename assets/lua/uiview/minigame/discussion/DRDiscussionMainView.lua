--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/4/22 14:47:37
    Comment     : 不间断讨论
]]
local UIViewBase   = require "Modules/UIView/UIViewBase"
local DRRound      = require "UIView/MiniGame/Discussion/DRRound"
local DRWheel      = require "UIView/MiniGame/Discussion/DRWheel"
local DRGameEx     = require "UIView/MiniGame/Discussion/DRGameEx"
local DRCamera     = require "UIView/MiniGame/Discussion/DRCamera"
local DRSayAnim    = require "UIView/MiniGame/Discussion/DRSayAnim"
local DRActor      = require "UIView/MiniGame/Discussion/DRActor"
local DRSoundEff   = require "UIView/MiniGame/Discussion/DRSoundEff"
local DREffect     = require "UIView/MiniGame/Discussion/DREffect"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local TimerTable   = require "Common/TimerTable"
local M            = class(UIViewBase)
local Speed        = 25
local FasterSpeed  = 3

--相机事件类型
local CameraEventType = {
    Focus = 1,  --聚焦
    Leave = 2   --离开
}

local HitState = {
    Miss = 0,   --未击中
    HitButFail = 1, --击中，但失败
    HitAndSuccess = 2, --击中，成功
}

local chapter_config = {
    [1] = {
        actors = {10031,10021,10032}, --塞蕾丝,小仓奏,雾切响子
        start_story = "",
        end_story = "",
        tip_story = "story_tip_1", --提示剧情
        has_game = true,
        bullte = "center_yandan5", --南4局
        uibullte = "center_yeqian_xuanzhongbutton_zidan3",
        mjicon = "",
        bullte_id = 10064,
        bgm = "HS_BGM_022_heat_up",
        camera_animation = "Discuss_cameraA1",
        role_animation = "Discuss_juese",
        say_animation =  "Discuss_cameraA1_TXT",
    },
    [2] = {
        actors = {10031,10021,10032}, --塞蕾丝,小仓奏,雾切响子
        start_story = "",
        end_story = "",
        tip_story = "story_tip_2", --提示剧情
        has_game = true,
        bullte = "center_yandan6", --25000点
        uibullte = "center_yeqian_xuanzhongbutton_zidan3",
        mjicon = "",
        bullte_id = 10065,
        bgm = "HS_BGM_022_heat_up",
        camera_animation = "Discuss_cameraB",
        role_animation = "Discuss_jueseB",
        say_animation =  "Discuss_cameraB_TXT",
    },
    [3] = {
        actors = {10031,10021,10032}, --塞蕾丝,小仓奏,雾切响子
        start_story = "",
        end_story = "",
        tip_story = "story_tip_3", --提示剧情
        has_game = true,
        bullte = "center_yandan3", --8索
        uibullte = "center_yeqian_xuanzhongbutton_zidan3",
        mjicon = "majiang_1",
        bullte_id = 10066,
        bgm = "HS_BGM_022_heat_up",
        camera_animation = "Discuss_cameraC",
        role_animation = "Discuss_jueseC",
        say_animation =  "Discuss_cameraC_TXT",
    },
    [4] = {
        actors = {10031,nil,10032}, --塞蕾丝,nil,雾切响子
        start_story = "",
        end_story = "",
        tip_story = "story_tip_4", --提示剧情
        has_game = true,
        bullte = "center_yandan4", --红5筒
        uibullte = "center_yeqian_xuanzhongbutton_zidan3",
        mjicon = "majiang_2",
        bullte_id = 10067,
        bgm = "HS_BGM_022_heat_up",
        camera_animation = "Discuss_cameraD",
        role_animation = "Discuss_jueseE",
        say_animation =  "Discuss_cameraD_TXT",
    },
    [5] = {
        actors = {10031,10021,10032}, --塞蕾丝,小仓奏,雾切响子
        start_story = "",
        end_story = "",
        tip_story = "story_tip_5", --提示剧情
        has_game = true,
        bullte = "center_yandan2", --2万
        uibullte = "center_yeqian_xuanzhongbutton_zidan3",
        mjicon = "majiang_3",
        bullte_id = 10068,
        bgm = "HS_BGM_022_heat_up",
        camera_animation = "Discuss_cameraE",
        role_animation = "Discuss_jueseF",
        say_animation =  "Discuss_cameraE_TXT",
    },
    [6] = {
        actors = {nil,10021,nil}, --nil,小仓奏,nil
        start_story = "",
        end_story = "",
        tip_story = "story_tip_6", --提示剧情
        has_game = true,
        bullte = "center_yandan1", --希望
        uibullte = "center_yeqian_xuanzhongbutton_zidan3",
        bullte_id = 10069,
        bgm = "HS_BGM_022_heat_up",
        camera_animation = "Discuss_cameraF",
        role_animation = "",
        say_animation =  "Discuss_cameraF_TXT",
    },
}
--音效定义
local SoundEffType = {

    Open = "HS_SE_030",
    Chapter = "HS_SE_109",
    ChangeRole = "",
    Shoot = "dr_game_fire",
    TxtFire = "",
    HitFail = "HS_SE_181",
    HitSuccess = "HS_SE_118",
    PoLun = "dr_game_pass",
    GlassBroken = "HS_SE_138",
    Pass = ""
}

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.uiCamera             = GameModules.UIMgr:GetCamera()
    self.prefabLoader         = PrefabLoader.new()
    self.roundIns             = DRRound.new(uiElemsBinder.roleNode,self.uiResLoaderCmptCache,self)
    self.wheelIns             = DRWheel.new(uiElemsBinder.wheelNode,self.uiResLoaderCmptCache,self)
    self.gameExIns            = DRGameEx.new(uiElemsBinder.gameExNode,self.uiResLoaderCmptCache,self)
    self.sayAimIns            = DRSayAnim.new(uiElemsBinder.sayAniNode,self.uiResLoaderCmptCache,self.uiCamera,self)
    self.soundEffIns          = DRSoundEff.new(uiElemsBinder.soundNode,self)
    self.effectIns            = DREffect.new(uiElemsBinder.effectNode,self)
    self.cameraIns            = nil
    self.dRLinkageModel       = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    self.drGameModel          = GameModules.ModelMgr:GetModel(EModelType.DRGameModel)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activityModel        = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.brokenBinder         = CommonHelper.GetUIElemBinder(uiElemsBinder.brokenNode)
    self.find_go              = nil
    self.target_go            = nil
    self.aim_go               = nil
    self.is_pc                = false
    self.is_playing_fire      = false
    self.is_ready_fire        = false
    self.is_game_start        = false
    self.is_load_scene        = false
    self.is_printing_text     = false
    self.wait_guide_close     = false
    self.is_playing_tip       = false
    self.ready_to_tip         = false
    self.own_that_bullet      = true  --有没有这种子弹
    self.is_game_pass         = false
    self.cur_chapter_config   = {}
    self.round_idx            = 0
    self.cur_role_idx         = nil
    self.hit_state            = HitState.Miss
    self.shoot_actor_idx      = nil --记录当前射击的角色idx
    --场景内部的
    self.sceneCamera         = nil
    self.bgCamera            = nil
    self.bulletCamera        = nil
    self.bullet_go           = nil
    self.temp_go             = nil
    self.check_point         = nil
    self.timerTable          = nil
    self.dR_hu_effect_go     = nil
    self.chapter             = 0
    self.storyId             = nil
    self.play_tip_idx        = 0
    self.actors              = {} --登场的角色
    self.actors_idx          = {} --下表索引
    self.is_exit_scene       = false
    self.story_view          = nil
    self.unlock              = false
    self.next_story_id       = nil
    self.mobile_click        = false
    self.touch_point         = nil
end

function M:OnShow(chapter,storyId,unlock,next_story_id)
    local uiElemsBinder = self.uiElemsBinder
    self.aim_go = uiElemsBinder.aimNode
    self.find_go = uiElemsBinder.find
    self.target_go = uiElemsBinder.anim
    self.is_pc = not csharp.Application.isMobilePlatform
    self.dR_hu_effect_go = self.uiElemsBinder.dRCinematicAnim
    self.chapter = chapter
    self.storyId = storyId
    self.unlock = unlock
    self.timerTable = TimerTable.new()
    self.next_story_id = next_story_id
    self:HideCtrlInStart()
    LoadingSceneHelper.LoadScene(SceneType.DiscussGame)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.guideBtn, self.OnClickGuide)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.sendBtn, self.OnClickSend)
    UITools.AddSelfClickHandle(self, uiElemsBinder.boomBtn, self.OnClickBoom)
    UITools.AddSelfPointHandle(self, uiElemsBinder.fastForwardBtn, self.OnClickFasterForward)
    Event.AddSelfListener(self,InternalEvt.discuss_game_guide_close,self.OnDiscussGameGuideClose)
    Event.AddSelfListener(self,InternalEvt.discuss_game_ready_close,self.OnDiscussGameReadyClose)
    Event.AddSelfListener(self,InternalEvt.discuss_game_rule_close,self.OnDiscussGameRuleClose)
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, InternalEvt.on_global_point_down, self.OnGlobalPointDown)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.soundEffIns:Destory()
    UpdateBeat:Remove(self.OnUpdate, self)
end

function M:Reset()
    self.sayAimIns:Reset()
    self.cameraIns:Reset()
    self.roundIns:Reset()
end

function M:OnDiscussGameGuideClose()

    if self.is_playing_tip then
        return
    end

    if self.wait_guide_close then
        --开始游戏吧
        self.wait_guide_close = false
        self:GameStart()
    else
        --当前没有进行提示
        if not self.is_playing_tip then
            self.cameraIns:SetAccelerate(1)
            self.sayAimIns:SetAccelerate(1)
            self.soundEffIns:SetAccelerate(1)
            self:SetActorSpineAccelerate(1)
        end
    end
end

function M:OnInnerEvtLevelLoaded(sceneName)
    if sceneName == "DiscussGame" then
        --关闭所有界面
        GameModules.UIMgr:CloseAllBut(UIViewDef.DRDiscussionMain.viewName)
        local CtrlNode = csharp.GameObject.Find("CtrlNode")
        if CtrlNode then
            local elemsbinder = CommonHelper.GetUIElemBinder(CtrlNode)
            local chapter_cfg = chapter_config[self.chapter]
            self.sceneCamera = elemsbinder.mainCamera
            self.bgCamera  = elemsbinder.hallCamera
            self.bulletCamera = elemsbinder.bulletCamera
            self.bullet_go = elemsbinder.bullet
            self.temp_go = elemsbinder.tmpGo
            self.fire_node = elemsbinder.fireNode
            self.cur_chapter_config = chapter_cfg
            --创建相机控制
            self.cameraIns = DRCamera.new(CtrlNode,self.uiResLoaderCmptCache,self)
            --注册相机事件
            self.cameraIns:BinderCameraReadyEvent(self.OnChapterPlayDone,self)
            self.cameraIns:BinderCameraFocusEvent(self.OnCameraFocus,self)
            self.cameraIns:BinderTipEvent(self.OnTipTrigger,self)
            --注册文本动画事件
            self.sayAimIns:BinderTxtFocusEvent(self.OnTxtFocus,self)
            --注册子弹事件
            self.roundIns:BinderShootEvent(self.OnShootDone,self)
            self.roundIns:BinderBulletEvent(self.OnClickBullet,self)
            --初始化相机控制
            self.cameraIns:InitCamera()
            --设置言弹
            local item_num = self.bagpackModel:GetItemNum(chapter_cfg.bullte_id)
            if item_num > 0 then
                local item_name = i18NStr["item_name_"..chapter_cfg.bullte_id]
                self.roundIns:SetBullet(chapter_cfg.uibullte,chapter_cfg.mjicon,item_name)
                self.wheelIns:SetBullet(chapter_cfg.uibullte,chapter_cfg.mjicon,item_name)
                self.own_that_bullet = true
            else
                self.own_that_bullet = false
                self.roundIns:SetBullet("center_icon2")
                self.wheelIns:SetBullet("center_icon2")
            end
            --播放bgm
            self.soundEffIns:PlayBGM(chapter_cfg.bgm)
            --设置子弹spr
            local txt_spr = LocalizationUtil.GetLanSprite(chapter_cfg.bullte,"DiscussGame", self.uiResLoaderCmptCache)
            elemsbinder.arrow.sprite = txt_spr

            --初始化登场角色
            local rolesNode = elemsbinder.roles
            for idx,role in pairs(chapter_cfg.actors or {}) do
                local node = rolesNode[idx]
                local resName = "dr_"..role
                local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
                local role_go = FunctionUtil.newObject(role_prfab, node.transform)
                local actor = DRActor.new(role,role_go,self)
                actor:SetActive(false)
                self.actors[role] = actor
                self.actors_idx[idx] = actor
            end
            --先把角色隐藏起来
        end
        self.is_load_scene = true
        local is_frist_enter = self.drGameModel:IsFirstEnter()
        if is_frist_enter then
            --询问是否进行引导
            self.drGameModel:SetFirstEnterDone()
            local msg = i18NStr.DR_ACTIVITY_NONSTOPDEBATE_GUIDE_POPUP
            UIHelper.ShowView(UIViewDef.CommonConfirm,msg,function()
                self.wait_guide_close = true
                self:OnClickGuide()
            end,function()
                self:GameStart()
            end,function()
                self:GameStart()
            end)
        else
            self:GameStart()
        end
    end
end

--游戏开始！！
function M:GameStart()
    UIHelper.ShowView(UIViewDef.DRDiscussionStart)
    self.soundEffIns:PlaySoundEff(SoundEffType.Open)
end

--游戏正式开始
function M:OnDiscussGameReadyClose()
    --播放章节动画
    --显示角色
    for _,actor in pairs(self.actors or {}) do
        actor:SetActive(true)
    end
    self.cameraIns:PlayChapterAnim()
    self.wheelIns:SetActive(true)
    self.soundEffIns:PlaySoundEffDelay(0.1,SoundEffType.Chapter)
    self.cameraIns:SetAccelerate(1)
    self.sayAimIns:SetAccelerate(1)
    self.soundEffIns:SetAccelerate(1)
    self:SetActorSpineAccelerate(1)
end

function M:OnDiscussGameRuleClose()
    if self.is_playing_tip then
        return
    end

    if self.is_game_pass then
        return
    end
    if self.is_ready_fire then
        return
    end
    if self.is_playing_fire then
        return
    end
    
    self.cameraIns:SetAccelerate(1)
    self.sayAimIns:SetAccelerate(1)
    self.soundEffIns:SetAccelerate(1)
    self:SetActorSpineAccelerate(1)
end

function M:HideCtrlInStart()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.closeBtn:SetActive(false)
    uiElemsBinder.tipBtn:SetActive(false)
    uiElemsBinder.guideBtn:SetActive(false)
    uiElemsBinder.fastForwardBtn:SetActive(false)
end

function M:ShowCtrl()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.closeBtn:SetActive(true)
    uiElemsBinder.tipBtn:SetActive(true)
    uiElemsBinder.guideBtn:SetActive(true)
    uiElemsBinder.fastForwardBtn:SetActive(true)
end

function M:OnChapterPlayDone()
    --章节动画播放完成
    if self.is_game_start then
        self.ready_to_tip = true
        return
    end
    self.wheelIns:SetActive(false)
    local chapter_cfg = self.cur_chapter_config
    if chapter_cfg then
        self.cameraIns:PlayAnimation(chapter_cfg.camera_animation,chapter_cfg.role_animation)
        self.sayAimIns:PlayAnimation(chapter_cfg.say_animation)
        self.is_game_start = true
        UpdateBeat:Add(self.OnUpdate, self)
    end
    self:ShowCtrl()
    self.roundIns:ReadyPanel()

end

function M:OnClickClose()
    --返回场景
    --销毁界面
    if self.is_ready_fire then
        return
    end
    if self.is_playing_fire then
        return
    end
    self.is_exit_scene = true
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall,nil, nil, nil,function()
       local is_act_end = self.dRLinkageModel:CheckIsActivityEnd(2,true,true)
       if not is_act_end then
           local act_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.DRLinkage)
           if self.activityModel:CheckActIsStart(act_data) then
              local story_id = self.is_game_pass and self.next_story_id or nil
              UIHelper.ShowView(UIViewDef.DRLinkageMain,true,story_id,self.chapter)
              --[[if story_id then
                 self.dRLinkageModel:drDoneChapter(self.chapter,story_id)
              end]]
           end
       end
    end)
    if self.story_view then
        self.story_view:OnClose()
        self.story_view:OnDestroy()
    end
end

function M:OnClickGuide()

    if self.is_game_pass then
        return
    end
    if self.is_ready_fire then
        return
    end
    if self.is_playing_fire then
        return
    end
    if self.cameraIns then
        if not self.is_playing_tip then
            self.cameraIns:SetAccelerate(0)
            self.sayAimIns:SetAccelerate(0)
            self.soundEffIns:SetAccelerate(0)
            self:SetActorSpineAccelerate(0)
        end
        UIHelper.ShowView(UIViewDef.DRDiscussionGuide)
    end
end

function M:OnClickRule()
    if self.is_game_pass then
        return
    end
    if self.is_ready_fire then
        return
    end
    if self.is_playing_fire then
        return
    end
    if self.cameraIns then
        if not self.is_playing_tip then
            self.cameraIns:SetAccelerate(0)
            self.sayAimIns:SetAccelerate(0)
            self.soundEffIns:SetAccelerate(0)
            self:SetActorSpineAccelerate(0)
        end
        UIHelper.ShowView(UIViewDef.DRDiscussionAbout)
    end 
end

function M:OnClickTip()
    --准备进入提示了
    if self.is_game_pass then
        return
    end
    if self.ready_to_tip then
        return
    end
    if self.is_ready_fire then
        return
    end
    self:TriggerGameTip()
end

function M:TriggerGameTip()
    
    if self.is_game_pass then
        return
    end
    if self.is_playing_tip then
        return
    end
    self.is_playing_tip = true
    self.cameraIns:SetAccelerate(0)
    self.sayAimIns:SetAccelerate(0)   
    self.soundEffIns:SetAccelerate(0) 
    
    self:SetActorSpineAccelerate(0)
    self:PlayTipStory()
end

function M:PlayTipStory()
    self.story_view = nil
    if self.story_go then
        csharp.GameObject.Destroy(self.story_go)
        self.story_go = nil
    end
    if self.story_view == nil then
        local uiElemsBinder = self.uiElemsBinder
        local view_def = UIViewDef.StoryInterpretation
        local aim_prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, view_def.prefabName)
        self.story_go = FunctionUtil.newObject(aim_prefab,uiElemsBinder.storyNode)
        self.story_view = self:CreateChildView(uiElemsBinder.storyNode,view_def,self.story_go)
    end
   --触发提示
   local cfg = self.cur_chapter_config
   local story_cfg = Configuration.GetStoryConfig(cfg.tip_story)
   --隐藏文本
   self.sayAimIns:FadeOut(0)
   self.story_view:Show(story_cfg,function()
        self.ready_to_tip = false
        self.is_playing_tip = false
        if self.is_exit_scene == false then
            self.cameraIns:SetAccelerate(1)
            self.sayAimIns:SetAccelerate(1)
            self.soundEffIns:SetAccelerate(1) 
            self:SetActorSpineAccelerate(1)
        end
   end)
end

function M:OnClickFasterForward(isDown)

    if self.is_game_pass then
        return
    end
    if not self.is_game_start then
        return
    end
    if self.ready_to_tip then
        return
    end

    if self.is_ready_fire then
        return
    end

    if self.is_playing_fire then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    if isDown then
        --加速
        self.sayAimIns:SetAccelerate(FasterSpeed)
        self.cameraIns:SetAccelerate(FasterSpeed)
        self.soundEffIns:SetAccelerate(FasterSpeed)
    else
        --恢复
        self.sayAimIns:SetAccelerate(1)
        self.cameraIns:SetAccelerate(1)
        self.soundEffIns:SetAccelerate(1)
    end
end

function M:OnClickSend()
    self:FireSpeech()
end

function M:OnClickBoom()
    self:FireBoom()
end

function M:FireSpeech()
    self.is_ready_fire = false
    self.is_playing_fire = true
    self.bullet_go.transform.position = self.fire_node.transform.position
    self.bullet_go:SetActive(true)
    self.soundEffIns:PlaySoundEff(SoundEffType.TxtFire)
end

function M:FireBoom()

    --暂停动画
    self.timerTable:Append(function()
        --关闭可能的弹窗
        local uiElemsBinder = self.uiElemsBinder

        uiElemsBinder.uIGaussianBlurLayer:SetActive(true)
       
        self.timerTable:Append(function()
            local texture2D = uiElemsBinder.rawImage.texture
            for k,img in ipairs(self.brokenBinder.poster or {}) do
                img.texture = texture2D
            end
            --先播放胡牌特效
            if self.dR_hu_effect_go then
                self.dR_hu_effect_go:SetActive(false)
                self.soundEffIns:PlaySoundEff(SoundEffType.PoLun)
                self.dR_hu_effect_go:SetActive(true)
            end
    
            self.timerTable:Append(function()
                --破碎效果
                uiElemsBinder.brokenNode:SetActive(true)
                self.soundEffIns:PlaySoundEffDelay(0.2,SoundEffType.GlassBroken)
                --通关
                local pass_time = 0
                self.timerTable:Append(function ()            
                    --break
                    self.soundEffIns:PlaySoundEff(SoundEffType.Pass)
                    --游戏结束
                    self.timerTable:Append(function()
                        self:OnClickClose()
                    end,2,1)
                end,2,1)
            end,1.6,1)
        end,0.1,1)
    end,0.5,1)
end

function M:CallNet()
    --通关
    if not self.unlock then
        self.dRLinkageModel:drDoneChapter(self.chapter,self.storyId)
    end
end

function M:OnTxtFocus(event_idx)
    local config = self.drGameModel:GetConfig(self.chapter)
    local speed = self.sayAimIns:GetSpeed()
    if event_idx >= 2 then
        self.round_idx = self.round_idx + 1
        if self.round_idx > #config then
            self.round_idx = 1
        end
        local cfg = config[self.round_idx]
        if cfg then
            self.sayAimIns:SayWord(cfg)
            self.soundEffIns:PlayVoice(cfg)
            self.gameExIns:SetRoles(cfg.seat)
            self.gameExIns:SetDisplay(cfg)
        end
        self.sayAimIns:FadeIn(0.1 / speed)
        self.sayAimIns:SetPos(cfg.offsetx,cfg.offsety)
        --角色表情设置
        if cfg then
            local actor = self.actors[cfg.role]
            if actor then
                actor:SetState(cfg.state)
            end
        end
    elseif event_idx <= 1 then
        self.sayAimIns:FadeOut(0.1 / speed)
        self.sayAimIns:Reset()
    end
end

function M:OnShootDone()
    --发射言弹
    self:FireSpeech()

end

function M:OnClickBullet()

    if self.is_playing_fire then
        return
    end
    if self.is_game_pass then
        return
    end
    if self.ready_to_tip then
        return
    end
    if self.is_ready_fire then
        return
    end

    --暂停
    self.cameraIns:SetAccelerate(0)
    self.sayAimIns:SetAccelerate(0)   
    self.soundEffIns:SetAccelerate(0) 
    self:SetActorSpineAccelerate(0)
    UIHelper.ShowView(UIViewDef.DRLinkageButtleBag,self.chapter,function ()
        --恢复播放
        self.cameraIns:SetAccelerate(1)
        self.sayAimIns:SetAccelerate(1)   
        self.soundEffIns:SetAccelerate(1)
        self:SetActorSpineAccelerate(1)
    end)
end

function M:OnCameraFocus(event_idx)
    if event_idx <= 3 then
        self.cur_role_idx = event_idx
        local actor = self.actors_idx[self.cur_role_idx]
        if actor then
            if self.is_ready_fire then
                self.is_ready_fire = false
            end
            self.roundIns:SetRoleShow(actor) 
        end
        self.soundEffIns:PlaySoundEff(SoundEffType.ChangeRole)
    else
        -- self.cur_role_idx = nil
        -- self.roundIns:SetRoleShow(nil)
    end
end

function M:OnTipTrigger(event_idx)
    --触发提示了
    self:TriggerGameTip()
end

function M:OnUpdate()
    if not self.is_game_start then
        self.mobile_click = false
        return
    end
    --跟踪鼠标(当前没有射出子弹，且有聚焦角色)
    local hover_ui = false

    if not self.is_playing_fire then
        local is_pause = self.cameraIns.speed <= 0
        if not is_pause then
            local t_pos = nil
            if self.is_pc then
                local mousePosition = csharp.Input.mousePosition
                mousePosition.z = 0
                t_pos = self.uiCamera:ScreenToWorldPoint(mousePosition)
                if csharp.Util.IsPointerOverUIObject() then
                    self.aim_go:SetActive(false)
                    hover_ui = true
                else
                    self.aim_go:SetActive(true)
                    local aim_w_pos = self.aim_go.transform.position
                    if self.sayAimIns:IsOverLabPoint(aim_w_pos) then
                        self.target_go:SetActive(true)
                        self.find_go:SetActive(false)
                    else
                        self.target_go:SetActive(false)
                        self.find_go:SetActive(true)
                    end
                end
                if t_pos then               
                    self.aim_go.transform.position = t_pos
                else
                    self.aim_go:SetActive(false)
                end
            end
    
            if self.cur_role_idx ~= nil then
                if self.is_pc then
                    if self.is_playing_tip == false and self.ready_to_tip == false and hover_ui == false and csharp.Input.GetMouseButtonUp(0) then
                        if self.own_that_bullet then
                            if  not self.is_ready_fire then
                                --点击
                                --获取点击的世界坐标
                                local mousePosition = csharp.Input.mousePosition
                                if mousePosition then
                                    local s_pos = self:RayWorldPos(mousePosition)
                                    self.temp_go.transform.position = s_pos
                                end
                                self.check_point = mousePosition
                                --判断是否需要触发提示
                                local show_tip = self.drGameModel:GetShowFireTip()
                                local check_w_p = self.uiCamera:ScreenToWorldPoint(self.check_point)

                                local is_ocp = self.sayAimIns:IsOverLabPoint(check_w_p)

                                if show_tip and is_ocp == false then
                                    --暂停动画
                                    self.cameraIns:SetAccelerate(0)
                                    self.sayAimIns:SetAccelerate(0)
                                    self.soundEffIns:SetAccelerate(0)
                                    self:SetActorSpineAccelerate(0)

                                    UIHelper.ShowView(UIViewDef.DRDiscussionFireTip,function ()
                                        --继续发射子弹
                                        self.cameraIns:SetAccelerate(1)
                                        self.sayAimIns:SetAccelerate(1)
                                        self.soundEffIns:SetAccelerate(1)
                                        self:SetActorSpineAccelerate(1)
                                        self.is_ready_fire = true 
                                        self.roundIns:Shoot()
                                        self.soundEffIns:PlaySoundEff(SoundEffType.Shoot)
                                    end)
                                else
                                    self.is_ready_fire = true 
                                    --发射子弹
                                    self.roundIns:Shoot()
                                    self.soundEffIns:PlaySoundEff(SoundEffType.Shoot)
                                end
                            end
                        else
                            self:ShowNotThatBallet()
                        end
                    end
                else
                    if self.is_playing_tip == false and self.ready_to_tip == false then

                        if self.mobile_click and self.touch_point then
                            self.mobile_click = false
                            if self.own_that_bullet then
                                if not self.is_ready_fire then
                                    local touch_position = self.touch_point
                                    touch_position.z = 0
                                    local t_pos2 = self.uiCamera:ScreenToWorldPoint(touch_position)
                                    local s_pos = self:RayWorldPos(touch_position)
                                    self.temp_go.transform.position = s_pos
                                    self.aim_go.transform.position = t_pos2
                            
                                    self.check_point = touch_position
                    
                                    local show_tip = self.drGameModel:GetShowFireTip()
                                    local check_w_p = self.uiCamera:ScreenToWorldPoint(self.check_point)
                                    local is_ocp = self.sayAimIns:IsOverLabPoint(check_w_p)
                                    if show_tip and is_ocp == false then
                                        --暂停动画
                                        self.cameraIns:SetAccelerate(0)
                                        self.sayAimIns:SetAccelerate(0)
                                        self.soundEffIns:SetAccelerate(0)
                                        self:SetActorSpineAccelerate(0)
                                        UIHelper.ShowView(UIViewDef.DRDiscussionFireTip,function ()
    
                                            --继续发射子弹
                                            self.cameraIns:SetAccelerate(1)
                                            self.sayAimIns:SetAccelerate(1)
                                            self.soundEffIns:SetAccelerate(1)
                                            self:SetActorSpineAccelerate(1)
                                            --继续发射
                                            self.aim_go:SetActive(true)
                                            self.is_ready_fire = true
                                            self.roundIns:Shoot()
                                            self.soundEffIns:PlaySoundEff(SoundEffType.Shoot)
                                            self:DelayCall()
                                        end)
                                    else
                                        self.aim_go:SetActive(true)
                                        self.is_ready_fire = true
                                        self.roundIns:Shoot()
                                        self.soundEffIns:PlaySoundEff(SoundEffType.Shoot)
                                        self:DelayCall()
                                    end
                                end
                            else
                                self:ShowNotThatBallet()
                            end
                        end
                    else
                        self.mobile_click = false
                        self.aim_go:SetActive(false)
                    end
                end 
            end
        end
    else
        self.mobile_click = false
        --打出子弹
        local direction = self.temp_go.transform.position - self.bullet_go.transform.position
        if direction ~= Vector3.zero then
            self.bullet_go.transform.position = Vector3.MoveTowards(self.bullet_go.transform.position, self.temp_go.transform.position, Speed * Time.deltaTime);
            self.bullet_go.transform.rotation = Quaternion.LookRotation(direction)
        else
            self.is_ready_fire = false
            self.is_playing_fire = false
            self.bullet_go:SetActive(false)
            --判断是否打中
            self.check_point.z = 0
            local check_w_p = self.uiCamera:ScreenToWorldPoint(self.check_point)
            --保证射击的角色等于判定的角色
            if self.cur_role_idx then
                if self.sayAimIns:IsOverLabPoint(check_w_p) then
                    --打中了
                    local is_flaw = self.sayAimIns:GetIsFlaw()
                    if is_flaw then
                        --破绽言论
                        --播放爆炸的效果
                        self.effectIns:PlayShootEffect(check_w_p,true)
                        self.sayAimIns:WorldBoom()
                        --暂停动画
                        self.roundIns:CleanPanel()     
                        self.cameraIns:SetAccelerate(0)
                        self.sayAimIns:SetAccelerate(0)
                        self.soundEffIns:SetAccelerate(0)
                        self:SetActorSpineAccelerate(0)
                        self:FireBoom()
                        self:CallNet()
                
                        self.is_game_pass = true
                        self.is_game_start = false
                        self.soundEffIns:PlaySoundEff(SoundEffType.HitSuccess)
                    else
                        self.effectIns:PlayShootEffect(check_w_p,false)
                        self.cameraIns:KeepCameraMove()
                        self.soundEffIns:PlaySoundEff(SoundEffType.HitFail)
                        self.roundIns:ShootDone()
                    end
                else
                    --没打中
                    self.cameraIns:KeepCameraMove()
                    self.roundIns:ShootDone()
                end  
            end
            self.check_point = nil
        end
    end

    --同步主相机FOV
    if self.sceneCamera then
        self.bulletCamera.fieldOfView = self.sceneCamera.fieldOfView
        if self.is_game_start then
            self.bgCamera.fieldOfView = self.sceneCamera.fieldOfView + 2
        end
    end
end

function M:DelayCall()
    self.timerTable:Append(function ()
        self.aim_go:SetActive(false)
    end,0.4,1)
end

function M:OnGlobalPointDown(is_touch_ui)
    if self.is_pc then
        return
    end
    if is_touch_ui then
        return
    end
    self.touch_point = nil
    if csharp.Input.touchCount > 0 then
        local touch = csharp.Input.GetTouch(0) 
        if touch.phase == csharp.TouchPhase.Began then
            self.touch_point = touch.position
        end
    end
    self.mobile_click = true
end

function M:ShowNotThatBallet()
    CommonHelper.ShowTips(i18NStr.DR_ACTIVITY_NONSTOPDEBATE_NOBULLET)
end

function M:SetActorSpineAccelerate(speed)
    for k,actor in pairs(self.actors or {}) do
        actor:SetAccelerate(speed)
    end
end

function M:RayWorldPos(mousePosition)
    mousePosition.z = - self.sceneCamera.transform.position.z
    local w_pos = self.sceneCamera:ScreenToWorldPoint(mousePosition)
    local hit = UnityEngine.Physics2D.Raycast(w_pos, Vector2.zero,1000, 1 << LayerMask.NameToLayer("MjTable"))
    if hit then
        return hit.point
    end
    return nil
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
