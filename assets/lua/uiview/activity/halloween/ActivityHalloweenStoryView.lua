--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/10/16 14:24:23
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

local lightColor = Color.New(1, 1, 1, 1)   
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1) 

--角色的命名
local names = {
    [10002] = "role_name_10002",
    [10021] = "role_name_10021",
    [10022] = "role_name_10022",
    [10007] = "role_name_10007",
    [10009] = "role_name_10009",
}

local face_2_spine = {
    ["normal"] = "Normal",
    ["smile"] = "WEIXIAO",
    ["happy"] = "KAIXIN",
    ["however"] = "WUNAI",
    ["angry"] = "SHENGQI",
    ["shy"] = "HAIXIU",
}

local actor_show_names = {}


function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.halloweenModel = GameModules.ModelMgr:GetModel(EModelType.HalloweenModel)
    self.stageBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.stage) --舞台
    actor_show_names = TableUtil.CloneTable(names)
    self.playing_story = nil
    self.playing_idx = nil
    self.playing_menus = nil
    self.auto_playing_cor = nil
    self.shake_cor = nil --目前只同一个时间只有一个物体抖动
    self.print_text_cor = nil
    self.call_back = nil
    self.is_auto_playing = false
    self.is_fast_playing = false
    self.is_printing_text = false 
    self.stage_actors = {}  --舞台登场角色 ，这里不创建类了
    self.Chapter = {} --故事章节
    self.chapter_id = nil ---
end

function M:OnShow(role_id,chapter_idx,call_back)
    
    self.call_back = call_back
    self.Chapter = self.halloweenModel:GetStoryConfig(role_id,chapter_idx)
    self.chapter_id = self.Chapter.chapter_id or 0
    -- self.Chapter = Configuration.comeback_story_config
    -- --这部分是测试代码
    -- local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    -- if tostring(my_user_id) == "111034320" then
    --     local path = "F:/StoryCfg/story_config_"..story_idx..".lua"
    --     local  file = io.open(path, "r")
    --     io.input(file)
    --     local str_tb = io.read("*a")
    --     local stringToTable = function(str)
    --        local _result = loadstring(str)
    --        return _result();
    --     end
    --     local newtb = stringToTable(str_tb)
    --     self.Chapter = newtb
    -- end
    SoundManager.StopBgMusic()
    self:PlayStoryOneByOne()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.ctrlMask, self.OnClickCtrlMask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.skipBtn, self.OnClickSkip)
    for k,v in pairs(self.stageBinder.menus or {}) do
        UITools.AddSelfClickHandle(self, v, self.OnClickMenuItem,k)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:ReplayBgMusic()
    if self.call_back then
        self.call_back()
    end
end

function M:ReplayBgMusic()
    --播放正常bgm
    local bg_name = "bgm_event_halloween"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_halloween, bg_name, SoundType.back, true)
    end   
end

--界面销毁
function M:OnDestroy()
    self:StopPrintTextCor()
    self:StopAutoPlayingCor()
    self:StopShakeCor()
end

function M:StopAutoPlayingCor()
    if self.auto_playing_cor then
        coroutine.stop(self.auto_playing_cor)
        self.auto_playing_cor = nil
    end
end

function M:StopPrintTextCor()
    if self.print_text_cor then
        coroutine.stop(self.print_text_cor)
        self.print_text_cor = nil
    end
end

function M:StopShakeCor()
    if self.shake_cor then
        coroutine.stop(self.shake_cor)
        self.shake_cor = nil
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickCtrlMask()
    
    if self.is_auto_playing then
        self.is_auto_playing = false
        self:RefreshBtnState()
        return
    end
    if self.is_fast_playing then
        self.is_fast_playing = false
        self:RefreshBtnState()
        return
    end

    --正在逐字出现
    if self.is_printing_text then
        self:StopPrintTextCor()
        local cur_story_item = self.playing_story[self.playing_idx]
        self.stageBinder.sayContent.text = i18NStr[cur_story_item.say]
        self.is_printing_text = false
    else
        self:PlayStoryOneByOne()
    end
end

function M:OnClickSkip()
    local tip = i18NStr.back_stroy_tip_skip
    CommonHelper.ShowConfirm(tip,function()
        CommonHelper.GameFlowLog("story_btn_skip_click",nil,self.chapter_id)
       self:OnClickClose()
    end)
end

--获取一个Actor
function M:GetOrCreateActor(role)
    if role == 0 or role == nil or role == "" then
        return 
    end
    if self.stage_actors[role] then
        return self.stage_actors[role]
    end
    local stageBinder = self.stageBinder
    local go = stageBinder["role_"..role]
    local name = i18NStr[actor_show_names[role]]
    local ele = CommonHelper.GetUIElemBinder(go)
    local actor = {
        role = role,
        go = go,
        face = nil,
        name = name,
        black = false,
        ele = ele,
        active = false,
    }
    -- --这里需要的spine定帧，直接把动画播完
    if ele and ele.skeleton then
        ele.skeleton.AnimationState.TimeScale = 1000
    end
    self.stage_actors[role] = actor
    return actor
end

function M:OnClickMenuItem(go,idx)
    local stageBinder = self.stageBinder
    if self.playing_menus == nil then
        return 
    end
    local cfg = self.playing_menus.items[idx]
    if cfg then
        if cfg.jump then
            local story_config = self.Chapter
            self.playing_idx = 0
            self.playing_story = story_config[cfg.jump]
            self:PlayStoryOneByOne()
        end
    end
    stageBinder.menuBox:SetActive(false)
end

function M:PlayStoryOneByOne()

    if self.playing_story == nil then
        local story_config = self.Chapter
        self.playing_idx = 0
        self.playing_story = story_config["StoryStart"]
    end

    self.playing_idx = self.playing_idx + 1 
    local cur_story_item = self.playing_story[self.playing_idx]
    if cur_story_item then
        if cur_story_item.jump then --跳到别的Block
            local jump_block = cur_story_item.jump
            local jump_story = self.Chapter[jump_block]
            self.playing_story = jump_story or {}
            self.playing_idx = 0
            self:PlayStoryOneByOne() 
        elseif cur_story_item.menu then  --选项

            self.is_fast_playing = false
            self.is_auto_playing = false
            self:RefreshBtnState()
            self:ShowOptionsMenu(cur_story_item)
        elseif cur_story_item.commends and cur_story_item.say == nil then
            self:RunCommends(cur_story_item)
            --单独只是指令的话
            if self.is_fast_playing or self.is_auto_playing  then
                self:PlayStoryOneByOne()
            end
        else
            if cur_story_item.commends then
                self:RunCommends(cur_story_item)
            end
            self:RunOneCommendItem(cur_story_item)
            self:ShowSayContent(cur_story_item) 
        end
    else
       self:OnClickClose()
    end
end

function M:RefreshBtnState()

end

function M:ShowSayContent(cfg)
    if cfg == nil then
        return 
    end
    local stageBinder = self.stageBinder

    if cfg.role == 0 then --旁白
        stageBinder.sayName.text = ""
        stageBinder.icon:SetActive(false)
        for _,actor in pairs(self.stage_actors or {}) do
            if actor and actor.active == true then
                local ele = actor.ele
                if ele and ele.skeleton then
                    ele.skeleton.color = greyColor
                end
                actor.active = false
            end
        end
    else
        --当前没有激活的角色暗下去
        for _,actor in pairs(self.stage_actors or {}) do
            if actor and actor.active == true then
                local ele = actor.ele
                if ele and ele.skeleton then
                    ele.skeleton.color = greyColor
                end
                actor.active = false
            end
        end

        local actor = self.stage_actors[cfg.role]
        local ele = actor.ele
        if ele and ele.skeleton then
            ele.skeleton.color = lightColor
        end
        actor.active = true
        stageBinder.sayName.text = actor.name
        stageBinder.icon:SetActive(cfg.role ~= 99999)
    end

    stageBinder.sayBox:SetActive(true)
    self:StopPrintTextCor()
    self.print_text_cor = coroutine.start(self.PrintStoryContent, self,i18NStr[cfg.say])
end

function M:PrintStoryContent(content)

    if content == nil  then
        self:PlayStoryOneByOne()
        return
    end

    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end

    local str = ""
    self.is_printing_text = true
    for _,v in pairs(tb) do
        str = str..v
        self.stageBinder.sayContent.text = str
        local wait_time = self.is_fast_playing and 0.0 or 0.01
        coroutine.wait(wait_time)
    end
    self.is_printing_text = false
    --自动播放的话，播放下一句
    local next_time = self.is_fast_playing and 1 / 8 or 1
    if self.is_auto_playing or self.is_fast_playing then
        coroutine.wait(next_time)
        self:PlayStoryOneByOne()
    end
end

function M:ShowOptionsMenu(menu_cfg)
    local stageBinder = self.stageBinder
    for idx = #menu_cfg.items,4 do
        stageBinder.menus[idx]:SetActive(false)
    end
    stageBinder.menuBox:SetActive(true)
    for idx,v in pairs(menu_cfg.items or {}) do
        stageBinder.menus[idx]:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(stageBinder.menus[idx])
        ele.name.resizeTextForBestFit = true
        ele.name.text = i18NStr[v.text]
    end
    self.playing_menus = menu_cfg
end

--执行指令
function M:RunCommends(cfg)

    if cfg == nil or cfg.commends == nil then
        return 
    end
    for _, commend in pairs(cfg.commends) do
        self:RunOneCommendItem(commend)
    end
end

function M:RunOneCommendItem(commend)

    if commend == nil then
        return 
    end

    local stageBinder = self.stageBinder
    local actor = self:GetOrCreateActor(commend.role) or {}
    local go = actor.go
    local ele = actor.ele
    if commend.move and go then  
        --移动的指令
        local to = commend.to
        local time = commend.time or 0
        if go and to then
            local aim = stageBinder[commend.to]
            go:SetActive(true)
            go.transform:DOKill()
            local sacle = go.transform.localScale
            go.transform:DOMove(aim.transform.position,time):OnComplete(function()
                local trans_x = 1
                if to == "center" or to == "left" then
                    trans_x = math.abs(sacle.x)
                elseif to == "right" then
                    trans_x = -math.abs(sacle.x)
                end
                go.transform.localScale = cache_vec3:Set( trans_x,sacle.y,sacle.z)
            end)
        end
    end

    if commend.fadeIn and ele then --渐入
        local time = commend.time or 0
        local aim_color = ele.skeleton.color
        csharp.Util.DOTweenFloatTo(function(x)
            ele.skeleton.color = Color.New(aim_color.r,aim_color.g,aim_color.b,x)
        end,0,1,time)
    end

    if commend.fadeOut and ele then --渐出
        local time = commend.time or 0
        local aim_color = ele.skeleton.color
        csharp.Util.DOTweenFloatTo(function(x)
            ele.skeleton.color = Color.New(aim_color.r,aim_color.g,aim_color.b,x)
        end,1,0,time)
    end

    if commend.state and ele then
        --表情
        if actor.face ~= commend.state then
            local state = commend.state
            local skin_name = face_2_spine[state]
            ele.skeleton.Skeleton:SetSkin(skin_name)
            ele.skeleton.Skeleton:SetSlotsToSetupPose()
            actor.face = state          
        end
    end

    if commend.shake and go then
        -- 人物抖动
        local count = commend.count or 1
        self:StartShake(go,count)
    end

    if commend.cameraShake then
        --相机抖动
        local count = commend.count or 1
        self:StartShake(self.uiElemsBinder.stage,count)
    end

    if commend.bgm then
        --bgm
        local bg_name = commend.bgm
        if not SoundManager.IsPlayActBgMusic(bg_name) then
            SoundManager.PlayWithPath(EResType.Audios_halloween, bg_name, SoundType.back, true)
        end    
    end

    if commend.effect then
        --音效
        SoundManager.PlayWithPath(EResType.Audios_halloween, commend.effect, SoundType.RoleAct)
    end

    if commend.scene then
        --场景
        if stageBinder.bg then
            stageBinder.bg.gameObject:SetActive(true)
            stageBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityNewHalloweenStory",commend.scene)
        end
    end

    if commend.pauseBgm then
        --bgm暂停
        SoundManager.PauseAudioByType(SoundType.back,true)
    end
   
    if commend.resumeBgm then
        --bgm继续
        SoundManager.PauseAudioByType(SoundType.back,false)
    end

    --切换场景
    if commend.changeScene then
        stageBinder.circle_Mask:SetActive(false)
        stageBinder.circle_Mask:SetActive(true)
                
        csharp.Util.DOTweenFloatTo(function(x)
            if x >= 1 then
                stageBinder.bg.gameObject:SetActive(true)
                stageBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityNewHalloweenStory",commend.to ) 
            end
        end,0,1,1.29)
    end

    --修改命名
    if commend.sayRoleName then
        if commend.role then
            local actor = self:GetOrCreateActor(commend.role)
            if actor then
                actor.name = i18NStr[commend.sayRoleName]
            end
        end
    end
end

function M:StartShake(go,count)
    self:StopShakeCor()
    self.shake_cor = coroutine.start(self.Shake, self,go,count)
end

function M:Shake(go,count)
    local orign = go.transform.position
    local wait_time = self.is_fast_playing and 0.0 or 0.01
    for i = 1,count do
        for i = 1,10 do
            local posx = math.random(-10,10) / 1000
            local posy = math.random(-10,10) / 1000
            local pos = cache_vec3:Set(  orign.x + posx,orign.y + posy,orign.z)
            go.transform.position = pos
            coroutine.wait(wait_time)
        end
    end
    go.transform.position = orign
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
