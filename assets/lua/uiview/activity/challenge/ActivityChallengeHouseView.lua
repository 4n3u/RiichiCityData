--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/30 17:37:41
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local M = class(UIViewBase)


local story_cfg_1 = {
    {
        role = 10007,
        content = "ACT_CL_STORY_1_1",
        bg = "auto",
        spine = true
    },
    {
        role = 0,
        content = "ACT_CL_STORY_1_2"
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_1_3",
        ask = "ACT_ASK_1"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_1_4",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_1_5",
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_1_6",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_1_7",
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_1_8",
        ask = "ACT_ASK_2"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_1_9",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_1_10",
    },   
    {
        role = 0,
        content = "ACT_CL_STORY_1_11",
    },
    {
        role = 0,
        unlock = true
    },
}

local story_cfg_2 = {
    {
        role = 10007,
        content = "ACT_CL_STORY_2_1",
        bg = "auto",
        spine = true
    },
    {
        role = 0,
        content = "ACT_CL_STORY_2_2"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_2_3"
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_2_4",
        ask = "ACT_ASK_3"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_2_5"
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_2_6",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_2_7",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_2_8",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_2_9",
    },
    {
        role = 0,
        unlock = true
    },
}


local story_cfg_3 = {
    {
        role = 0,
        content = "ACT_CL_STORY_3_1",
        spine = false,
        bg = "blazingsoul_img_bg_02"
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_3_2",
        ask = "ACT_ASK_4"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_3_3"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_3_4",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_3_5",
    },
    {
        role = 10007,
        spine = true,
        content = "ACT_CL_STORY_3_6",
        recall = true --回忆
    },
    {
        role = 0,
        spine = false,
        content = "ACT_CL_STORY_3_7",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_3_8",
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_4_1",
        spine = true,
        ask = "ACT_ASK_5"
    },
    {
        role = 0,
        unlock = true
    },
}

local story_cfg_4 = {
    {
        role = 20003,
        content = "ACT_CL_STORY_4_1",
        bg = "auto",
        spine = false,
        ask = "ACT_ASK_5"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_4_2",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_4_3",
        bg = "blazingsoul_img_bg_03",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_4_4",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_4_5"
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_4_6",
        ask = "ACT_ASK_6"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_4_7",
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_4_8",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_4_9",
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_4_10",
        ask = "ACT_ASK_7"
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_4_11",
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_4_12",
        ask = "ACT_ASK_8"
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_4_13",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_4_14",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_4_15",
    },
    {
        role = 0,
        unlock = true
    },
}


local story_cfg_5 = {
    {
        role = 0,
        content = "ACT_CL_STORY_5_1",
        bg = "blazingsoul_img_bg_02",
        spine = true
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_5_2"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_5_3"
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_5_4",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_5_5"
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_5_6",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_5_7",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_5_8",
    },
    {
        role = 0,
        unlock = true
    },
}


local story_cfg_7 = {
    {
        role = 10007,
        content = "ACT_CL_STORY_6_1",
        bg = "auto",
        spine = true
    },
    {
        role = 0,
        content = "ACT_CL_STORY_6_2"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_6_3"
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_6_4",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_6_5"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_6_6",
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_6_7",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_6_8",
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_6_9",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_6_10",
    },
    {
        role = 0,
        unlock = true
    },
}

local story_cfg_6 = {
    {
        role = 10007,
        content = "ACT_CL_STORY_7_1",
        bg = "auto",
        spine = true
    },
    {
        role = 0,
        content = "ACT_CL_STORY_7_2"
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_7_3",
        ask = "ACT_ASK_1"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_7_4",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_7_5"
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_7_6",
        ask = "ACT_ASK_7"
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_7_7",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_7_8",
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_7_9",
        ask = "ACT_ASK_9"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_7_10",
    },
    {
        role = 10007,
        content = "ACT_CL_STORY_7_11",
    },
    {
        role = 0,
        content = "ACT_CL_STORY_7_12",
    },
    {
        role = 20003,
        content = "ACT_CL_STORY_7_13",
        ask = "ACT_ASK_10"
    },
    {
        role = 0,
        content = "ACT_CL_STORY_7_14",
    },
    {
        role = 0,
        unlock = true
    },
}



local story_cfg_1001 = {
   {
        role = 10007,
        content = "ACT_CL_STORY_OTHER_1",
        replay = true,
        bg = "auto",
        spine = true
    },
}

local story_cfg_1002 = {
    {
         role = 10007,
         content = "ACT_CL_STORY_OTHER_2",
         replay = true,
         bg = "auto",
         spine = true
     },
}

local story_cfg_1003 = {
    {
         role = 10007,
         content = "ACT_CL_STORY_OTHER_3",
         replay = true,
         bg = "auto",
         spine = true
     },
}

local story_cfg_1004 = {
    {
         role = 10007,
         content = "ACT_CL_STORY_OTHER_4",
         replay = true,
         bg = "auto",
         spine = true
     },
}

local story_config = {
    [1] = story_cfg_1,
    [2] = story_cfg_2,
    [3] = story_cfg_3,
    [4] = story_cfg_4,
    [5] = story_cfg_5,
    [6] = story_cfg_6,
    [7] = story_cfg_7,
    [1001] = story_cfg_1001,
    [1002] = story_cfg_1002,
    [1003] = story_cfg_1003,
    [1004] = story_cfg_1004
}

local skip_dis_show = {
    [1001] = true,
    [1002] = true,
    [1003] = true,
    [1004] = true
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.challengeModel = GameModules.ModelMgr:GetModel(EModelType.ChallengeModel)
    self.story_list = {}
    self.play_index = 0
    self.story_index = 0
    self.play_story_idx = 0
    self.role_go = nil
    self.activity_id = nil
    self.can_play_next = false
    self.play_story_cor = nil
    self.is_play_sound = nil
end

function M:OnShow()
    self.prefabLoader = PrefabLoader.new()
    self.timerTable = TimerTable.new()
    self.activity_id = self.ParentView:GetActivityId()
    self:RefreshBg()
    self:ShowRoleSpine()
    self.challengeModel:arenaHomeTalents(self.activity_id)
    self:PlayHouseBGM()
    -- self:Test()
end

function M:Test()
    self.story_list = {4}
    self.play_index = 0
    self.story_index =self.story_list[1]
    self:PlayStoryOneByOne()
end

--订阅事件
function M:OnInitEvent()
  
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.eventMask,self.OnClickEventMask) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.talentPanel,self.OnClickTalent) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.skipBtn,self.OnClickSkip) 
    
    for k,v in pairs(uiElemsBinder.asks) do
        UITools.AddSelfClickHandle(self,v,self.OnClickAsk,k) 
    end
    --NET_EVENT
    Event.AddSelfListener(self, NetEvt.arenaHomeTalents, self.OnArenaHomeTalents)
    Event.AddSelfListener(self, NetEvt.arenaHomeUnlockTalent, self.OnArenaHomeUnlockTalent)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

----------------------------------------OTHER_EVENT----------------------------------

function M:PlayHouseBGM()
    local bg_name = "bgm_rank_free"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end   
end

function M:RefreshBg(bg_name)
    local uiElemsBinder = self.uiElemsBinder
    if bg_name == nil then
        local cur_time = self.ParentView:GetCurTime()
        if cur_time then
            local res =""
            local h = tonumber(os.date("%H", cur_time))
            if h >= 5 and h <= 16 then
                res = "blazingsoul_img_bg"
            else
                res = "blazingsoul_img_bg_02"
            end
            uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeHouse",res)
        end
    else
        uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeHouse",bg_name)
    end   
end

function M:ShowRoleSpine()

    local uiElemsBinder = self.uiElemsBinder
    local role_prfab = self:LoadRoleSpine(10007)
    if self.role_go ~= nil then
        FunctionUtil.destroy(self.role_go)
        self.role_go = nil
    end
    self.role_go = FunctionUtil.newObject(role_prfab, uiElemsBinder.roleRtf.transform)
    self.role_go:SetActive(false)
end

function M:LoadRoleSpine(id)
    local cur_role_id = id or 10001
    local role_prfab = self.prefabLoader:Load(EResType.Spine, cur_role_id)
    return role_prfab
end

function M:ShowAsk(cfg)
    local count = 1
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.askPanel:SetActive(true)
    uiElemsBinder.skipBtn:SetActive(false)
    for k,v in pairs(uiElemsBinder.asks) do
        if k <= count then
            v:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(v)
            local content = csharp.Util.GetLimitText(ele.askContent,i18NStr[cfg.ask], 880, "...")
            ele.askContent.text = content
        else
            v:SetActive(false)
        end
    end
end

function M:ShowStoryContent(cfg,skip_aim)

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.storyPanel:SetActive(true)
    uiElemsBinder.skipBtn:SetActive(true and skip_dis_show[self.story_index] ~= true)
    if cfg.role == 0 then
        uiElemsBinder.roleName.text = ""
        uiElemsBinder.nameBg.gameObject:SetActive(false)
    else
        uiElemsBinder.nameBg.gameObject:SetActive(true)
        uiElemsBinder.nameBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeHouse","blazingsoul_frame_name_"..cfg.role)
        uiElemsBinder.roleName.text = i18NStr["role_name_"..cfg.role]
    end
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    if skip_aim == true then
        self.uiElemsBinder.storyContent.text = i18NStr[cfg.content]
        self.can_play_next = true
    else
        self.play_story_cor = coroutine.start(self.PrintStoryContent, self,i18NStr[cfg.content])
    end
end

--打字机效果
function M:PrintStoryContent(content)

    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    self.can_play_next = false
    local str = ""
    for k,v in pairs(tb) do
        str = str..v
        self.uiElemsBinder.storyContent.text = str
        coroutine.wait(0.01)
    end
    self.can_play_next = true
end

function M:ShowUnLockTalent(talent)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.talentPanel:SetActive(true)
    uiElemsBinder.skipBtn:SetActive(false)
    uiElemsBinder.talentName.text = i18NStr["ACT_TALENT_NAME_"..talent]
    uiElemsBinder.talentIcon.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeHouse","blazingsoul_icon_Talent_"..talent)  
    self.can_play_next = true
end

function M:PlayStoryOneByOne(is_skip_ask)

    local content_list = story_config[self.story_index]
    local is_dis_show = skip_dis_show[self.story_index]
    self.uiElemsBinder.closeBtn:SetActive( is_dis_show == true)
    if self.play_index < #content_list then
        local cfg = story_config[self.story_index][self.play_index + 1]

        if cfg.recall then
            self.uiElemsBinder.recall:SetActive(true)
        else
            self.uiElemsBinder.recall:SetActive(false)
        end

        
        --不同背景使用
        if cfg.bg == "auto" then
            self:RefreshBg()
        elseif cfg.bg ~= nil then
            self:RefreshBg(cfg.bg)
        end

        if not cfg.replay then
            if (cfg.role == 20003 and is_skip_ask) or cfg.role ~= 20003 then
                self.play_index = self.play_index + 1            
            end
        elseif cfg.replay then
            if not self.is_play_sound then
                SoundManager.PlayWithPathByRole(EResType.Audios_blazingsoul,"baihexiang1",SoundType.RoleAct,10007)
                self.is_play_sound = true
            end
        end
        --不是最后一个故事
        if cfg.unlock then
            self.challengeModel:arenaHomeUnlockTalent(self.activity_id,self.story_index)
            self.uiElemsBinder.askPanel:SetActive(false)
            self.uiElemsBinder.storyPanel:SetActive(false)
            return 
        end
        if cfg.role == 20003 and not is_skip_ask then
            self:ShowAsk(cfg)
        else
            self:ShowStoryContent(cfg)
        end
        if cfg.spine == true  then
            if cfg.role == 20003 and not is_skip_ask then
            else
                self.role_go:SetActive(true)
            end
        elseif cfg.spine == false then
            self.role_go:SetActive(false)
        end
    else
        if self.story_index < self.story_list[#self.story_list] then
            self.play_story_idx = self.play_story_idx + 1
            self.story_index = self.story_list[self.play_story_idx]
            self.play_index = 0
            self:PlayStoryOneByOne(false)
        else
            --播放结束
            self.uiElemsBinder.closeBtn:SetActive(true)
            self.uiElemsBinder.askPanel:SetActive(false)
            self.uiElemsBinder.storyPanel:SetActive(false)
            local bef_cfg = story_config[self.story_index][self.play_index]
            if bef_cfg and bef_cfg.unlock then
                self.challengeModel:arenaHomeUnlockTalent(self.activity_id,self.story_index)
            end
        end
    end
end

function M:OnClickSkip()

    local idx = self.story_index
    local story_cfg = story_config[idx]
    local aim_idx = nil
    local bg = nil
    local spine = nil

    local cur_play_idx = self.play_index
    for i = cur_play_idx + 1 ,#story_cfg do
        local cfg = story_cfg[i]

        if cfg.bg then
            bg = cfg.bg
        end
        if cfg.spine then
            spine = cfg.spine
        end

        if cfg.role == 20003 or cfg.unlock then
            aim_idx = i
            break
        end
    end

    if aim_idx then
        --上一个情节
        self.play_index = aim_idx
        local cfg = story_cfg[aim_idx - 1]
        if cfg then
            if cfg.role ~= 20003 then
                self:ShowStoryContent(cfg,true)
            else
                self:ShowAsk(cfg)
            end
            --不同背景使用

            if bg ~= nil then
                if bg == "auto" then
                    self:RefreshBg()
                elseif bg ~= nil then
                    self:RefreshBg(bg)
                end
            end

            if spine ~= nil then
                if spine == true  then
                    self.role_go:SetActive(true)
                elseif spine == false then
                    self.role_go:SetActive(false)
                end
            end
        end
        --目前这个情节
        local cfg_now = story_cfg[aim_idx]
        if cfg_now.unlock then
            self.can_play_next = false
            self.challengeModel:arenaHomeUnlockTalent(self.activity_id,self.story_index)
            self.uiElemsBinder.storyPanel:SetActive(false)
        elseif cfg_now.role == 20003 then
            self:ShowAsk(cfg_now)
        end
    else
        self:PlayStoryOneByOne(false)
    end
end

function M:OnClickClose()
    self.ParentView:ShowCurrencyBar()
    self.ParentView:PlayActMusic()
    self:Close()
end

function M:OnClickEventMask()
    if self.can_play_next then
        self:PlayStoryOneByOne(false)
    end
end

function M:OnClickTalent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.talentPanel:SetActive(false)
    --不是最后一个剧情
    if self.story_index ~= self.story_list[#self.story_list] then
        self:PlayStoryOneByOne(false)
    else
        uiElemsBinder.closeBtn:SetActive(true)
        self:PlayOtherStory()
    end
end

function M:OnClickAsk(go,idx)

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.askPanel:SetActive(false)
    self:PlayStoryOneByOne(true)
end

function M:OnArenaHomeTalents(data,req_data)

    local talent_story_data = self.challengeModel:GetTalentStoryData()
    log("the talent_story_data %s",TableUtil.ToString(talent_story_data))
    if talent_story_data and #talent_story_data > 0 then
        self.story_list = talent_story_data
        self.play_index = 0
        self.play_story_idx = 1
        self.story_index = self.story_list[1]
        self:PlayStoryOneByOne(false)
    else
        self:PlayOtherStory()
    end
end

function M:PlayOtherStory()

    local cur_time = self.ParentView:GetCurTime()
    if cur_time then
        local h = tonumber(os.date("%H", cur_time))
        if h >= 5 and h <= 10 then
            self.story_list = {1001}
        elseif h >=11 and h<= 16 then
            self.story_list = {1002}
        elseif h >= 17 and h <= 23 then
            self.story_list = {1003}
        else
            self.story_list = {1004}
        end
        self.play_index = 0
        self.play_story_idx = 1
        self.story_index = self.story_list[1]
        self:PlayStoryOneByOne(false)
    end
end

function M:OnArenaHomeUnlockTalent(data,req_data)
    --展示解锁成功
    local talent = req_data.talent
    self:ShowUnLockTalent(talent)
    self.challengeModel:arenaMainPageInfo(self.activity_id)
end

function M:UpdateLanguage()
    
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.talentUnLockTxt.text = i18NStr.ACT_CL_TALENT_UNLOCK
    uiElemsBinder.talentUnLockTip.text = i18NStr.ACT_CL_TALENT_UNLOCK_TIP
    uiElemsBinder.jumpTxt.text =  i18NStr.ACT_CL_STORY_JUMP
end


return M
