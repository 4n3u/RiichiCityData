--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:24:23
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

local lightColor = Color.New(1, 1, 1, 1)   
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1) 
local blackColor = Color.New(82 / 255,81 / 255,81 / 255,1)


local names = {
    [10001] = "role_name_10001",
    [10002] = "role_name_10002",
    [10003] = "role_name_10003",
    [10010] = "role_name_10010",
    [10011] = "role_name_10011",
    [10013] = "role_name_10013",
    [20004] = "role_name_20004",
    [199991] = "ACT_WV_MONSTER_001",
    [199992] = "ACT_WV_MONSTER_006",
    [199993] = "ACT_WV_MONSTER_006",
    [199994] = "ACT_WV_MONSTER_005",
    [199995] = "ACT_WV_MONSTER_002",
    [199996] = "ACT_WV_MONSTER_003",
    [199999] = "ACT_WV_MONSTER_004",
    [199998] = "ACT_WV_MONSTER_006",
    [199997] = "ACT_WV_MONSTER_006",
    [199981] = "role_name_10003",
    [199982] = "ACT_WV_MONSTER_005"
}

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.whiteLoverModel = GameModules.ModelMgr:GetModel(EModelType.WhiteLoverModel)
    self.stageBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.stage) --舞台
    self.playing_story = nil
    self.playing_idx = nil
    self.playing_menus = nil
    self.auto_playing_cor = nil
    self.shake_cor = nil --目前只同一个时间只有一个物体抖动
    self.print_text_cor = nil
    self.is_auto_playing = false
    self.is_fast_playing = false
    self.is_printing_text = false 
    self.stage_actors = {}  --舞台登场角色 ，这里不创建类了
    self.Chapter = {} --故事章节
    self.data = nil
    self.activity_id = nil
    self.story_idx = nil
end

function M:OnShow(activity_id,data,story_idx)
    if activity_id == nil or data == nil or story_idx == nil then
        self:Close()
        return 
    end
    self.data = data
    self.story_idx = story_idx
    self.Chapter = Configuration["story_config_"..story_idx]
    self.activity_id = activity_id
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    if tostring(my_user_id) == "111034320" then
        local path = "F:/StoryCfg/story_config_"..story_idx..".lua"
        local  file = io.open(path, "r")
        io.input(file)
        local str_tb = io.read("*a")
        local stringToTable = function(str)
           local _result = loadstring(str)
           return _result();
        end
        local newtb = stringToTable(str_tb)
        self.Chapter = newtb
     end   
    self:InitBaseInfo()
    self:PlayStoryOneByOne()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.ctrlMask, self.OnClickCtrlMask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.autoPlayBtn, self.OnClickAutoPlay)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fastBtn, self.OnClickFastPlay)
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
    self:PlayActBGM("bg_wv_customs_select")
end

function M:PlayActBGM(bg_name)
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_whitelover, bg_name, SoundType.back, true)
    end     
end


--界面销毁
function M:OnDestroy()
    self:StopPrintTextCor()
    self:StopAutoPlayingCor()
    self:StopShakeCor()
end

function M:InitBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local cfg = self.Chapter
    uiElemsBinder.storyTitle.text =  string.format("Ep.%s - %s",self.data.level, i18NStr[cfg.title or ""])

    if cfg.coverBG == 5 then
        uiElemsBinder.bg.gameObject:SetActive(false)
        uiElemsBinder.bgRaw:SetActive(true)
    else
        uiElemsBinder.bg.gameObject:SetActive(true)
        uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverBattle","activity_fight_bg_"..(cfg.coverBG or 1))
        uiElemsBinder.bgRaw:SetActive(false)
    end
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

--自动播放，遇到选项停止
function M:OnClickAutoPlay()
    local cur_story_item = self.playing_story[self.playing_idx]
    if cur_story_item and  cur_story_item.menu then
        return 
    end
    if self.is_fast_playing then
        --停止
        self.is_fast_playing = false
    end

    if self.is_auto_playing then
        --停止
        self.is_auto_playing = false
    else
        --开始
        self.is_auto_playing = true
    end

    if not self.is_printing_text then
        self:PlayStoryOneByOne()
    end

    self:RefreshBtnState()
end

function M:OnClickFastPlay()
    local cur_story_item = self.playing_story[self.playing_idx]
    if cur_story_item and  cur_story_item.menu then
        return 
    end

    if self.is_auto_playing then
        self.is_auto_playing = false
    end

    if self.is_fast_playing then
        --停止
        self.is_fast_playing = false
    else
        --开始
        self.is_fast_playing = true
    end
    if not self.is_printing_text then
        self:PlayStoryOneByOne()
    end
    self:RefreshBtnState()
end

function M:OnClickSkip()

    CommonHelper.GameFlowLog("activity_wv_story_skip_click",self.data.level)
    if self.data and self.data.status ~= EnumDefine.TaskStatus.Finish and self.data.status ~= EnumDefine.TaskStatus.Received  then
         --标记已完成
         self.whiteLoverModel:fantasyAdvTriggerStory(self.activity_id,self.data.level)
    end


    self:Close()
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
    local name = i18NStr[names[role]]
    local actor = {
        role = role,
        go = go,
        face = nil,
        name = name,
        black = false
    }
    
    if role == 199998 or role == 199993 or role == 199997 or role == 199992 then
        local img = actor.go:GetComponent("Image")
        img.color = blackColor
        local childCount= actor.go.transform.childCount
        for i = 1,childCount do
            local face = actor.go.transform:GetChild(i - 1)
            if face then
                local face_img = face:GetComponent("Image")
                face_img.color = blackColor
            end
        end     
        actor.black = true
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
       self:OnClickSkip()
    end
end

function M:RefreshBtnState()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.autoNormal:SetActive(not self.is_auto_playing)
    uiElemsBinder.autoLight:SetActive(self.is_auto_playing)
    uiElemsBinder.fastNormal:SetActive(not self.is_fast_playing)
    uiElemsBinder.fastLight:SetActive(self.is_fast_playing)
end

function M:ShowSayContent(cfg)
    if cfg == nil then
        return 
    end
    local stageBinder = self.stageBinder

    if cfg.role == 0 then --旁白
        stageBinder.nameBg:SetActive(false)
        stageBinder.sayName.text = ""
        for _,actor in pairs(self.stage_actors or {}) do
            if actor and actor.black == false then
                local face_img = nil
                local img = actor.go:GetComponent("Image")
                if actor.face then
                    face_img = actor.face:GetComponent("Image")
                    face_img.color = greyColor
                end
                img.color = greyColor
            end
        end
    else
        stageBinder.nameBg:SetActive(true)
        --当前没有激活的角色暗下去
        for _,actor in pairs(self.stage_actors or {}) do
            if actor and actor.black == false then
                local face_img = nil
                local img = actor.go:GetComponent("Image")
                if actor.face then
                    face_img = actor.face:GetComponent("Image")
                    face_img.color = actor.role ~= cfg.role and greyColor or lightColor
                end
                img.color = actor.role ~= cfg.role and greyColor or lightColor
            end
        end
        local actor = self.stage_actors[cfg.role]
        stageBinder.sayName.text = actor.name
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

    if commend.fadeIn and go then --渐入

        local ele = CommonHelper.GetUIElemBinder(go)
        local time = commend.time or 0
        csharp.Util.DOTweenFloatTo(function(x)
            FunctionUtil.SetCanvasGroupAlpha(ele.canvas,x)
        end,0,1,time)
    end

    if commend.fadeOut and go then --渐出

        local ele = CommonHelper.GetUIElemBinder(go)
        local time = commend.time or 0
        csharp.Util.DOTweenFloatTo(function(x)
            FunctionUtil.SetCanvasGroupAlpha(ele.canvas,x)
        end,1,0,time)
    end

    if commend.state and go then
        --表情
        local state = commend.state
        local childCount= go.transform.childCount
        for i = 1,childCount do
            local face = go.transform:GetChild(i - 1)
            if face  then
                if face.name == state then
                    --切换表情
                    actor.face = face
                    face.gameObject:SetActive(true) 
                else
                    face.gameObject:SetActive(false) 
                end
            end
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
            SoundManager.PlayWithPath(EResType.Audios_whitelover, bg_name, SoundType.back, true)
        end    
    end

    if commend.effect then
        --音效
        SoundManager.PlayWithPath(EResType.Audios_whitelover, commend.effect, SoundType.RoleAct)
    end

    if commend.scene then
        --场景
        if stageBinder.bg then

            if commend.scene == 5 then
                self.uiElemsBinder.bgRaw:SetActive(true)
                stageBinder.bg.gameObject:SetActive(false)
            else
                stageBinder.bg.gameObject:SetActive(true)
                self.uiElemsBinder.bgRaw:SetActive(false)
                stageBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverBattle","activity_fight_bg_"..commend.scene)
            end          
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
                if commend.to == 5 then
                    self.uiElemsBinder.bgRaw:SetActive(true)
                    stageBinder.bg.gameObject:SetActive(false)
                else
                    self.uiElemsBinder.bgRaw:SetActive(false)
                    stageBinder.bg.gameObject:SetActive(true)
                    stageBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverBattle","activity_fight_bg_"..commend.to )
                end
            end
        end,0,1,1.29)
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
    uiElemsBinder.autoPlayTxt1.text = i18NStr.PLOT_AUTO
    uiElemsBinder.autoPlayTxt2.text = i18NStr.PLOT_AUTO
    uiElemsBinder.fastPlayTxt1.text = i18NStr.PLOT_FAST
    uiElemsBinder.fastPlayTxt2.text = i18NStr.PLOT_FAST
    uiElemsBinder.skipTxt1.text = i18NStr.PLOT_SKIP
    uiElemsBinder.skipTxt2.text = i18NStr.PLOT_SKIP
end

return M
