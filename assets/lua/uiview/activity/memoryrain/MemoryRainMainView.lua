--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MemoryRainMainViewBinder
---@field animRoot UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field loveValueBtn UnityEngine.GameObject
---@field gameBtn UnityEngine.GameObject
---@field changeRoleBtn UnityEngine.GameObject
---@field rainTaskBtn UnityEngine.GameObject
---@field rainDiaryBtn UnityEngine.GameObject
---@field timeText UnityEngine.UI.Text
---@field loveValueText UnityEngine.UI.Text
---@field roleImg UnityEngine.UI.Image
---@field findMemoriesRedPoint UnityEngine.GameObject
---@field rainTaskRedPoint UnityEngine.GameObject
---@field rainDiaryRedPoint UnityEngine.GameObject
---@field dialogView UnityEngine.GameObject
---@field endDialog UnityEngine.GameObject
---@field contentTxt UnityEngine.UI.Text
---@field roleNameText UnityEngine.UI.Text


function M:OnBindVariable()
    ---@type MemoryRainMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type MemoryRainModel
    self.MemoryRainDiaryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryRainModel)
    ---@type ActivityModel
    self.ActivityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.curActivityData = self.ActivityModel:GetActivityData(EnumDefine.ActivityType.RainMem)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.curShowRoleId = self.curShowRoleId or 1
    self.MemoryRainDiaryModel:rainMemInfo()
    self.curConentIndex = 1
    self:PlayActBgMusic()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.loveValueBtn,self.OnClickLoveValueBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)

    UITools.AddSelfClickHandle(self,uiElemsBinder.rainTaskBtn,self.OnClickRainTaskBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rainDiaryBtn,self.OnClickRainDiaryBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.gameBtn,self.OnClickGameBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.changeRoleBtn,self.OnClickChangeRoleBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleClick,self.OnClickRoleImg)


    Event.AddSelfListener(self, NetEvt.rainMemInfo, self.OnRefresh)
    Event.AddSelfListener(self, InternalEvt.hide_taskRed, self.HideTaskRed)
    Event.AddSelfListener(self, InternalEvt.replay_mainAnimator, self.OnReplayMainAnimator)
    Event.AddSelfListener(self, InternalEvt.collectionMemDone, self.OnHideRainEff)
end

function M:OnReplayMainAnimator()
    self.uiElemsBinder.animator:Play("MemoryRainMainPanel_into", 0, 0)
end

function M:HideTaskRed()
    ---@type rainMemInfoData
    local rainMemInfoData = self.MemoryRainDiaryModel:GetRainMemInfoData()
    if rainMemInfoData and rainMemInfoData.redPointShop then
        self.MemoryRainDiaryModel:rainMemInfo(nil,true)
    end
    self.uiElemsBinder.rainTaskRedPoint:SetActive(false)
end

function M:OnRefresh(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    ---@type rainMemInfoData
    local rainMemInfoData = self.MemoryRainDiaryModel:GetRainMemInfoData()
    local loveValue = self.bagpackModel:GetItemNum(EnumDefine.ItemID.LoveValue)
    uiElemsBinder.loveValueText.text = loveValue
    uiElemsBinder.rainDiaryRedPoint:SetActive(rainMemInfoData.redPointTask)
    uiElemsBinder.rainTaskRedPoint:SetActive(rainMemInfoData.redPointShop)
    uiElemsBinder.findMemoriesRedPoint:SetActive(rainMemInfoData.redPointGame)
    local isNotPlayAudio = self:CheckPlotPlay(rainMemInfoData.startStoryShow,rainMemInfoData.endStoryShow)
    local playResult
    if req_data and req_data.isNotPlayRoleAudio or isNotPlayAudio then
        --领奖的时候会播放语音，屏蔽
        playResult = true
    else
        playResult = false
    end
    self:RefreshRoleShow(playResult)
    --[[local state = csharp.PlayerPrefs.GetInt("newxxxx",0)
    self:CheckPlotPlay(state == 0)]]

    self.uiElemsBinder.rainEff:SetActive(not rainMemInfoData.collectMementoDone)
end

function M:OnHideRainEff()
    self.uiElemsBinder.rainEff:SetActive(false)
end

function M:PlayActBgMusic()
    local bg_name = "bgm_mo_Palpitation_AfterRain"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("storyBgm", bg_name, SoundType.back, true)
    end
end

--检测剧情播放
function M:CheckPlotPlay(startStoryShow,endStoryShow)
    if startStoryShow then
        --csharp.PlayerPrefs.SetInt("newxxxx",1)
        CommonHelper.PlayStoryByFileName("story_800401",function()
            --1.播放Bgm
            self:PlayActBgMusic()
            self.MemoryRainDiaryModel:rainMemDoneStory(1)
            --2.回到大厅
            UIHelper.HideView(UIViewDef.Activity)
            UIHelper.HideView(UIViewDef.MemoryRainMain)
            --3.播放动效

            --self.uiElemsBinder.animator:Play("转场动画", 0, 0)
            --4.重新打开界面
            --self.uiElemsBinder.animator:Play("打开动效", 0, 0)
        end,true)
        return true
    elseif endStoryShow then

    end
    return false
end

function M:RefreshRoleShow(playResult)
    local rolePathStr = "center_role_"..self.curShowRoleId
    for i,v in pairs(self.uiElemsBinder.roleList) do
        v:SetActive(i == self.curShowRoleId)
    end
    --[[self.uiElemsBinder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MemoryRainMain", rolePathStr)
    self.uiElemsBinder.roleImg:SetNativeSize()]]
    self.uiElemsBinder.roleNameText.text = i18NStr["story_role_name_80040"..self.curShowRoleId]
    self:ShowRoleTalkText(playResult)
end

function M:ShowRoleTalkText(playResult)
    local i18MsgStr = self:GetRoleTalkI18Str()
    local soundId,roleId
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not playResult then
        csharp.soundMgr:StopAudioByType(SoundType.Voice)
    end
    if self.curActivityData and serverTime >= self.curActivityData.endTime and serverTime <= self.curActivityData.receiveEndTime then
        soundId,roleId = self:PalyRoleTalkAudio(true)
        if not playResult then
            SoundManager.PlayWithRole(roleId,0,0, soundId, SoundType.Voice)
        end
        --如果是切换角色后的第一次播放，则播放打字机效果
        if self.changeFirstPlay then
            self.changeFirstPlay = false
            self.uiElemsBinder.endDialog:SetActive(false)
            self:ShowContent(i18MsgStr.."end", self.uiElemsBinder.contentTxt, function()
                self.uiElemsBinder.endDialog:SetActive(true)
            end, 0.01)
        else
            self.uiElemsBinder.contentTxt.text = i18NStr[i18MsgStr.."end"]
        end
    else
        self.uiElemsBinder.endDialog:SetActive(false)
        if self.curConentIndex > 3 then
            self.curConentIndex = 1
        end
        self:ShowContent(i18MsgStr..self.curConentIndex, self.uiElemsBinder.contentTxt, function()
            self.uiElemsBinder.endDialog:SetActive(true)
        end, 0.01)
        soundId,roleId = self:PalyRoleTalkAudio()
        self.curConentIndex = self.curConentIndex + 1
        if not playResult then
            SoundManager.PlayWithRole(roleId,0,0, soundId, SoundType.Voice)
        end
    end
end

function M:ShowContent(content_key, contentTxt, on_play_end, eff_delay_t)
    --storyBinder.storyContent.text = i18NStr[content_key]
    contentTxt.text = ""
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.play_story_cor = coroutine.start(self.PrintStoryContent, self, i18NStr[content_key], contentTxt, on_play_end, eff_delay_t)
end

--打字机效果
function M:PrintStoryContent(content, contentTxt, on_play_end, eff_delay_t)
    if eff_delay_t ~= nil and eff_delay_t > 0 then
        coroutine.wait(eff_delay_t)
    end
    local tb = {}
    if not content then
        return
    end
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    self.can_play_next = false
    local str = ""
    for k,v in pairs(tb) do
        str = str..v
        contentTxt.text = str
        coroutine.wait(0.004)
    end
    self.can_play_next = true
    if on_play_end ~= nil then
        on_play_end()
    end
end

function M:PalyRoleTalkAudio(isEnd)
    local audioId,roleId
    if self.curShowRoleId == 1 then
        roleId = 10025
    elseif self.curShowRoleId == 2 then
        roleId = 10026
    elseif self.curShowRoleId == 3 then
        roleId = 10027
    elseif self.curShowRoleId == 4 then
        roleId = 10028
    end
    if isEnd then
        if self.curShowRoleId == 1 then
            audioId = 5006
        elseif self.curShowRoleId == 2 then
            audioId = 4005
        elseif self.curShowRoleId == 3 then
            audioId = 4009
        elseif self.curShowRoleId == 4 then
            audioId = 4011
        end
    else
        if self.curShowRoleId == 1 then
            if self.curConentIndex == 1 then
                audioId = 5001
            elseif self.curConentIndex == 2 then
                audioId = 5013
            elseif self.curConentIndex == 3 then
                audioId = 5005
            end
        elseif self.curShowRoleId == 2 then
            if self.curConentIndex == 1 then
                audioId = 5005
            elseif self.curConentIndex == 2 then
                audioId = 3001
            elseif self.curConentIndex == 3 then
                audioId = 5010
            end
        elseif self.curShowRoleId == 3 then
            if self.curConentIndex == 1 then
                audioId = 5001
            elseif self.curConentIndex == 2 then
                audioId = 6001
            elseif self.curConentIndex == 3 then
                audioId = 6002
            end
        elseif self.curShowRoleId == 4 then
            if self.curConentIndex == 1 then
                audioId = 3001
            elseif self.curConentIndex == 2 then
                audioId = 5006
            elseif self.curConentIndex == 3 then
                audioId = 6001
            end
        end
    end
    return audioId,roleId
end

function M:GetRoleTalkI18Str()
    local talkI18Str
    if self.curShowRoleId == 1 then
        talkI18Str = "act_mor_lobby_c1_"
    elseif self.curShowRoleId == 2 then
        talkI18Str = "act_mor_lobby_c2_"
    elseif self.curShowRoleId == 3 then
        talkI18Str = "act_mor_lobby_c3_"
    elseif self.curShowRoleId == 4 then
        talkI18Str = "act_mor_lobby_c4_"
    end
    return talkI18Str
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickRainTaskBtn()
    CommonHelper.GameFlowLog("activity_mo_gift_click")
    self.MemoryRainDiaryModel:PlayClickAudio()
    self.uiElemsBinder.rainTaskBtnAnimator:Play("ClickAnim", 0, 0)
    self.timerTable:Append(function()
        UIHelper.ShowView(UIViewDef.MemoryRainTask)
    end,0.15,1)
end

function M:OnClickRainDiaryBtn()
    CommonHelper.GameFlowLog("activity_mo_quests_click")
    self.MemoryRainDiaryModel:PlayClickAudio()
    self.uiElemsBinder.rainDiaryBtnAnimator:Play("ClickAnim", 0, 0)
    self.timerTable:Append(function()
        SoundManager.StopAudioByType(SoundType.Voice)
        UIHelper.ShowView(UIViewDef.MemoryRainDiary)
    end,0.15,1)
end

function M:OnClickChangeRoleBtn()
    self.MemoryRainDiaryModel:PlayClickAudio()
    self.changeFirstPlay = true
    self.curShowRoleId = self.curShowRoleId + 1
    if self.curShowRoleId > 4 then
        self.curShowRoleId = 1
    end
    self:RefreshRoleShow()
end

function M:OnClickRoleImg()
    self:ShowRoleTalkText()
end

function M:OnClickGameBtn()
    CommonHelper.GameFlowLog("activity_mo_game_click")
    self.MemoryRainDiaryModel:PlayClickAudio()
    self.uiElemsBinder.findMemoriesBtnAnimator:Play("ClickAnim", 0, 0)
    self.timerTable:Append(function()
        UIHelper.ShowView(UIViewDef.MemoriesOfRainGame,213001,function()
            ---@type MemoryRainModel
            local MemoryRainDiaryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryRainModel)
            MemoryRainDiaryModel:rainMemInfo()
        end)
    end,0.15,1)
end

function M:OnClickLoveValueBtn(go)
    self.MemoryRainDiaryModel:PlayClickAudio()
    local pos = go.transform.position
    pos.y = pos.y - 0.1
    pos.x = pos.x - 0.2
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_mor_change_memories_bt3, pos)
end

function M:OnClickTip()
    self.MemoryRainDiaryModel:PlayClickAudio()
    UIHelper.ShowView(UIViewDef.MemoryRainRule)
end

function M:OnClickClose()
    self.MemoryRainDiaryModel:PlayClickAudio()
    self.uiElemsBinder.animator:Play("MemoryRainMainPanel_close", 0, 0)
    self:DelayClose(0.45)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.MemoryRainDiaryModel:HideTipsPanel()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.loveTipsText.text = i18NStr.act_mor_change_memories_bt2
    uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_mor_time)
end

return M
