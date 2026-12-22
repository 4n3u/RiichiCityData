
local UIViewBase   = require "Modules/UIView/UIViewBase"
local StoryInfoCmp = require "UIView/Activity/Anniversary35rd/StoryInfoCmp"
local AddressCmp   = require "UIView/Activity/Anniversary35rd/AddressCmp"
local StoryMap     = require "UIView/Activity/Anniversary35rd/StoryMap"
local TimerTable   = require "Common/TimerTable"

local M            = class(UIViewBase)

local Ann35StoryStatus = {

    Invisible = 0, --不可见
    Lock      = 1, --未解锁
    Todo      = 2, --未完成
    Finish    = 3, --已完成
    Receive   = 4, --已领取
}


function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activity_id          = 0
    self.address_list         = {}
    self.bef_address_cmp      = nil
    self.storyMap             = StoryMap.new(uiElemsBinder.mapGo,self.uiResLoaderCmptCache,self)
    self.storyInfo            = StoryInfoCmp.new(uiElemsBinder.storyInfoNode,self.uiResLoaderCmptCache,self)
    self.anniversary35rdModel = GameModules.ModelMgr:GetModel(EModelType.Anniversary35rdModel)
    for _,go in pairs(uiElemsBinder.adds or {}) do
        local pos = go.transform.position
        local ele = CommonHelper.GetUIElemBinder(go)
        local addGo = FunctionUtil.newObject(uiElemsBinder.addressNode,uiElemsBinder.addressContainer)
        local addcmp = AddressCmp.new(addGo,self.uiResLoaderCmptCache,self)
        self.address_list[ele.chapter] = addcmp
        addcmp:SetActive(false)
        addcmp:SetPos(pos)
        addcmp:SetChapter(ele.chapter)
    end
    self.done_last_story = false
    self.timerTable = nil
end

function M:OnShow(activity_id)
    local uiElemsBinder = self.uiElemsBinder
    self.activity_id = activity_id
    --切换
    self.timerTable = TimerTable.new()
    self.anniversary35rdModel:anniversary35LevelInfo(self.activity_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfClickHandle(self, uiElemsBinder.building, self.OnClickBuilding)
    for k,cmp in pairs(self.address_list or {}) do
        cmp:BindCallFunc(self,self.OnAddressClick)
    end
    Event.AddSelfListener(self, NetEvt.anniversary35LevelInfo, self.OnAnniversary35LevelInfo)
    Event.AddSelfListener(self, NetEvt.anniversary35DoneLevel, self.OnAnniversary35DoneLevel)
    Event.AddSelfListener(self, NetEvt.anniversary35ReceiveLevelDone,self.OnAnniversary35ReceiveLevelDone)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:PlayMainBgm()
    
    local bg_name = "bgm_event_35rd_main"
    if not SoundManager.IsPlayBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name, SoundType.back, true)
    end    
end

function M:PlayActBgm(bgm_name)
    if not SoundManager.IsPlayActBgMusic(bgm_name) then
        SoundManager.PlayWithPath(EResType.Audios_storyBgm, bgm_name, SoundType.back, true)
    end     
end


function M:HideStoryInfo()
    self.storyInfo:SetActive(false)
    if self.bef_address_cmp then
        self.bef_address_cmp:SetActive(true)
        self.bef_address_cmp = nil
    end
end

function M:ReceivedAward(id)
    self.anniversary35rdModel:anniversary35ReceiveLevelDone(self.activity_id,id)
end

function M:OnAddressClick(cmp,pos,chapter_id)

    local level_data = self.anniversary35rdModel:GetLevelData()
    if level_data == nil then
        return
    end
    local chapter_data = level_data.levelList[chapter_id]
    if chapter_data == nil then
        return
    end
    if chapter_data.status == Ann35StoryStatus.Lock then
        return
    end

    local cur_time = CommonHelper.GetCurrSrvTime() 
    if chapter_data.openAt > cur_time then
        return
    end

    --镜头移动到这里
    self.storyInfo:SetActive(false)
    self.storyInfo:SetPos(pos)
    self.storyInfo:SetData(chapter_data)
    if self.bef_address_cmp then
        self.bef_address_cmp:SetActive(true)
    end
    cmp:SetData(chapter_data)
    self.storyMap:Focus(pos,function()      
        cmp:SetActive(false) 
        self.bef_address_cmp = cmp
        self.storyInfo:SetActive(true)    
    end)
end

function M:StoryPlayDone(chapter_id,id,is_skip)

    local level_data = self.anniversary35rdModel:GetLevelData()
    if level_data == nil then
        return
    end
    local aim_data = level_data.levelList[id]

    if aim_data.status == Ann35StoryStatus.Receive then 
        return
    end
    local done_type = is_skip and 2 or 3
    self.anniversary35rdModel:anniversary35DoneLevel(self.activity_id,id,done_type)
    if id == 9 then
        Event.Brocast(InternalEvt.anniversary35ChangeBg)
        self.ViewGo:SetActive(false)
        self.done_last_story = true
    end
end

function M:OnClickClose()
    self:PlayMainBgm()
    self:Close()
end

function M:OnClickHome()
    self.anniversary35rdModel:ComeHome()
end

function M:OnClickBuilding()
    UIHelper.ShowView(UIViewDef.Anniversary35rdSurprise,self.activity_id)
    CommonHelper.GameFlowLog("activity_35rd_music_display")
end

function M:OnAnniversary35LevelInfo()
    local level_data = self.anniversary35rdModel:GetLevelData()
    if level_data == nil then
        return
    end
    local last_idx = nil
    for k,v in pairs(level_data.levelList or {}) do
        local id = v.id
        local addcmp = self.address_list[id]  
        addcmp:SetData(v)
        if v.status == Ann35StoryStatus.Todo
        or v.status == Ann35StoryStatus.Finish 
        or v.status == Ann35StoryStatus.Receive
        then
         last_idx = v.id
        end
        
        if v.status == Ann35StoryStatus.Invisible then
            addcmp:SetActive(false)
        else
            addcmp:SetActive(true)
        end
    end

    --第九章是否完成了
    local chapter9 = level_data.levelList[9]
    if chapter9.status == Ann35StoryStatus.Receive then
        --定位到第二章
        local address = self.address_list[2]
        local pos = address:GetPos()
        self.storyMap:Focus(pos)
        self.storyInfo:SetActive(false)
    else
        local address = self.address_list[last_idx]
        local pos = address:GetPos()
        local id = self.storyInfo:GetId()
        if id == nil or id ~= last_idx then 
            self.storyMap:Focus(pos)
            self.storyInfo:SetActive(false)
        else
            self.storyInfo:SetActive(false)
        end
    end

    --判断是否要切bgm 
    local story_5 = level_data.levelList[5] 
    if story_5.status == Ann35StoryStatus.Finish or story_5.status == Ann35StoryStatus.Receive then
        self:PlayActBgm("bgm_event_35rd_2")
    else
        self:PlayActBgm("bgm_event_35rd_1")
    end

    --第一次进来默认播第一章
    local one_chapter = level_data.levelList[1]
    if one_chapter and one_chapter.status == Ann35StoryStatus.Todo then
        local open_story = "story_801301"
        SoundManager.StopBgMusic()
        CommonHelper.PlayStoryByFileName(open_story,function(chapter_id,is_skip)
            local done_type = is_skip and 2 or 3
           self.anniversary35rdModel:anniversary35DoneLevel(self.activity_id,1,done_type)
        end,true)
    else
        --判断有没有未领取的奖励，自动领取掉
        --修改
        for k,v in pairs(level_data.levelList or {}) do
            if v.status == Ann35StoryStatus.Finish then--决赛
                self:ReceivedAward(v.id)
               break
            end
         end
    end   
   
end

function M:OnAnniversary35DoneLevel(data,req_data)
    self.anniversary35rdModel:anniversary35LevelInfo(self.activity_id)
    if self.done_last_story then
        self.anniversary35rdModel:anniversary35Info(self.activity_id)
    end
end

function M:OnAnniversary35ReceiveLevelDone(data,req_data,rewards)
    if self.done_last_story then
        self.timerTable:Append(function()
            CommonHelper.ShowReward(rewards)
            self:Close()
        end,0.3,1)
    else
        if rewards then
            CommonHelper.ShowReward(rewards)
        end
        self.anniversary35rdModel:anniversary35LevelInfo(self.activity_id)
    end
    
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.anniversary35rdModel:anniversary35Info(self.activity_id)
end

--界面销毁
function M:OnDestroy()
   self.storyInfo:Destroy()
   for k,v in pairs(self.address_list or {}) do
      v:Destroy()
   end
   self.address_list = {}
   self.storyMap:Destroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.storyInfo:UpdateLanguage()
end

return M
