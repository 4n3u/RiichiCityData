--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/10/16 14:24:23
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local Director = require "UIView/KindFungus/Director"
local StoryCtrl = require "UIView/KindFungus/StoryCtrl"

local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.story_config         = nil
    self.ctrl_config          = nil
    self.director             = nil
    self.storyCtrl            = nil
    self.prefabLoader         = nil
    self.call_back            = nil 
    self.chapter_id           = 0
    self.replay_bef_bgm       = nil
    self.is_skip              = false
    self.is_end               = false
    self.delay_close_and_call = false  --界面延时关闭，但是callback提前调用
end

--剧本，其他配置
function M:OnShow(story_config,call_back,replay_bgm,delay_close_and_call)
    self.story_config = story_config
    self.call_back = call_back
    self.replay_bef_bgm = replay_bgm
    self.delay_close_and_call = delay_close_and_call

    self.prefabLoader = PrefabLoader.new()
    self.storyCtrl = StoryCtrl.new(self.uiElemsBinder.rT,self.uiResLoaderCmptCache,self)
    --创建一个导演
    self.director = Director.new(self.uiElemsBinder.director,self.uiResLoaderCmptCache,self.prefabLoader,self)
    self.director:SetStory(story_config)
    --设置ctrl
    if story_config then
        self.storyCtrl:InitCtrl(story_config.Controller)
    end
    self.director:SetStoryCtrl(self.storyCtrl)
    self.storyCtrl:SetDirector(self.director)
    self.director:Action()
    --埋点
    if story_config and story_config.chapter_id then
        self.chapter_id = story_config.chapter_id
        CommonHelper.GameFlowLog("story_activation",nil,self.chapter_id)
    end
    self.storyCtrl:SetChapterId(self.chapter_id)
    --打断大厅BGM倒计时
    self.isLoopTimer = GameHelper.StopHallBGMTimer()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.replay_bef_bgm then
        --重新进来前的播放bgm
        self:ReplayBgMusic()
    end
    if self.call_back then
        self.call_back(self.chapter_id,self.is_skip)
    end
end

function M:OnCloseSelf()
    if self.delay_close_and_call then
        if self.call_back then
            self.call_back(self.chapter_id,self.is_skip)
            self.call_back = nil
        end
        self:DelayClose(0.2)
    else
        self:Close()
    end
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.ReconnectConfirm,i18NStr.PC_CLOSE_DOUBLECHECK_TEXT, function()
        UnityEngine.Application.Quit()
    end)
end

function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    self.director:Destroy()
    self.storyCtrl:Destroy()
end


function M:ReplayBgMusic()
    --播放进来前的bgm
    -- local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    -- local use_bgm_id = bagpackModel:GetEquipID(EnumDefine.ItemType.HallBGM)    
    -- local bg_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.HallBGM,use_bgm_id) 
    -- if not SoundManager.IsPlayBgMusic(bg_name) then
    --     SoundManager.PlayBgMusic(bg_name)
    -- end
    if self.isLoopTimer then
        GameHelper.PlayDefaultBGM()
        return
    end
    local audioSource = SoundManager.GetBgmAudioSource()
    if audioSource then
        audioSource.time = 0
    end
    SoundManager.PauseAudioByType(SoundType.back,false)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

--外部GM调用
function M:RefreshStory(cfg)
    self.story_config = cfg
    self.director:SetStory(cfg)
end

function M:GenGrids()
    self.director:GenGrids()
end

function M:SetI18Cfg(cfg)
    self.director:SetI18Cfg(cfg)
end

return M
