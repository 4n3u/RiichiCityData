--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/30 17:53:07
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)


local currency_icon = {
    [0] = "blazingsoul_icon_duelcoin_top",
    [1] = "blazingsoul_icon_honor_top"
}
local phase_config = {
    [0] = "C",
    [1] = "B",
    [2] = "A",
    [3] = "S",
    [4] = "S"
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.challenge_type = nil
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.challengeModel = GameModules.ModelMgr:GetModel(EModelType.ChallengeModel)
end

function M:OnShow(challenge_type)
    self.challenge_type = challenge_type
    self.activity_data = self.ParentView:GetActivityData()
    self.activity_id = self.ParentView:GetActivityId()
    self:RefreshUIShow()
    -- self:ShowRoleSpine()
    self.challengeModel:arenaInfo(self.activity_id,self.challenge_type)
    if challenge_type == 0 then
        SoundManager.PlayWithPathByRole(EResType.Audios_blazingsoul,"xiahai1",SoundType.RoleAct,10009)
    else
        SoundManager.PlayWithPathByRole(EResType.Audios_blazingsoul,"xiahai3",SoundType.RoleAct,10009)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleInfoMask,self.OnClickRoleInfoMask) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleInfoBtn,self.OnClickRoleInfo) 
    Event.AddSelfListener(self, NetEvt.arenaInfo, self.OnArenaInfo)
    for k,v in pairs(uiElemsBinder.rivals or {}) do
        local ele = CommonHelper.GetUIElemBinder(v)
        UITools.AddSelfClickHandle(self,ele.item,self.OnClickRivalItem,k)
        UITools.AddSelfClickHandle(self,ele.challengeBtn,self.OnClickChallenge,k)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.pre_arena_level = nil
end

--界面销毁
function M:OnDestroy()
end

------------------------------------OTHER_EVENT-----------------------------------------
function M:RefreshUIShow()
    local uiElemsBinder = self.uiElemsBinder
    if self.challenge_type == 0 then
        uiElemsBinder.titleBg1:SetActive(true)
        uiElemsBinder.titleBg2:SetActive(false)
    else
        uiElemsBinder.titleBg1:SetActive(false)
        uiElemsBinder.titleBg2:SetActive(true)
    end
    uiElemsBinder.challengeEndTime.text = self.ParentView:GetActEndTimeDesc()
end

function M:OnClickClose()

    local task_view = self.ParentView:GetChildView("ActivityChallengeTaskView")
    if task_view and task_view.IsShow then
        self.ParentView:HideCurrencyBar()
        --刷新一下任务列表
        self.challengeModel:arenaTaskProgress(self.activity_id)
    end
    
    self:Close()
end

function M:OnClickHome()
    self.ParentView:OnClickClose()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityChallengeTip,i18NStr.ACT_CL_ARENA_TIP_TITLE,i18NStr.ACT_CL_ARENA_TIP_CONTENT)
end

function M:OnClickRivalItem(go,idx)
    local arena_data = self.challengeModel:GetArenaData(self.challenge_type)
    if arena_data then
        local data = arena_data.bossConfigList[idx]
        if data then
            local is_ex_time = self.ParentView:IsExchangeTime()
            UIHelper.ShowView(UIViewDef.ActivityChallengeRivalInfo,data, self.challenge_type, arena_data.level, self.ParentView:GetActivityData(),is_ex_time)
        end
    end
end

function M:OnClickChallenge(go,idx)
    --是否是兑换期间
    local is_ex_time = self.ParentView:IsExchangeTime()
    if is_ex_time then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return 
    end

    local arena_data = self.challengeModel:GetArenaData(self.challenge_type)
    if arena_data then
        local data = arena_data.bossConfigList[idx]
        if data then
            local main_page_data = self.challengeModel:GetMainPageData()
            if arena_data.leftDefeatBossTimes <= 0 and data.phase < 4 then
                --挑战次数不足
                CommonHelper.ShowTips(i18NStr.ACT_BATTLE_TIMES_LIMIT)
                return
            end
            if main_page_data.actPoints > 0 then
                UIHelper.ShowView(UIViewDef.ActivityChallengeBattle, self.activity_data, data, self.challenge_type)
                --self:Close()
            else
                --提示
                CommonHelper.ShowTips(i18NStr.ACT_BATTLE_POINTS_LIMIT)
            end
        end
    end
end

function M:OnArenaInfo(data,req_data)
    local arena_data = self.challengeModel:GetArenaData(self.challenge_type)
    local uiElemsBinder = self.uiElemsBinder
    if arena_data then
        local less_times = string.format(i18NStr.ACT_CL_LESS_TIMES,arena_data.leftDefeatBossTimes)  
        uiElemsBinder.lessCount.text = less_times
        uiElemsBinder.lessCount2.text = less_times
        local data_list = arena_data.bossConfigList
        local cur_lv = arena_data.level
        local cur_phase = arena_data.phase
        uiElemsBinder.roleStage.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeArena", "blazingsoul_text_"..cur_phase)
        for k,v in pairs(uiElemsBinder.rivals or {}) do
            local ele = CommonHelper.GetUIElemBinder(v)
            if k <= #data_list then
                local data = data_list[k]
                v:SetActive(true)
                ele.challengeTxt.text = i18NStr.ACT_CL_TO_CL
                ele.rewardTxt.text = i18NStr.ACT_CL_WIN_REWARD
                
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeMain", currency_icon[self.challenge_type])
                local award_num = 0
                local target_id = self.challenge_type == 0 and 10021 or 10022
                for k,v in pairs(data.award or {}) do
                    if v.itemId == target_id then
                        award_num = v.count
                    end
                end
                ele.awardNum.text = award_num
                if data.phase >= 4 then
                    ele.stage.gameObject:SetActive(false)
                    ele.headUnKnow:SetActive(true)
                    ele.head.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeArena", "blazingsoul_icon_npc_boss")
                    if #data.award == 0 then
                        ele.receive.text = i18NStr.ACT_CL_AWARD_GET
                        ele.receive.gameObject:SetActive(true)
                        ele.awardNode:SetActive(false)
                    else
                        ele.receive.gameObject:SetActive(false)
                        ele.awardNode:SetActive(true)
                    end
                else
                    ele.headUnKnow:SetActive(false)
                    ele.stage.gameObject:SetActive(true)
                    ele.head.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeArena", "blazingsoul_icon_npc")
                    ele.stage.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeArena", "blazingsoul_text_"..data.phase)
                end

               if cur_lv >= data.openLevel then
                    ele.activeNode:SetActive(true)
                    ele.lockNode:SetActive(false)
                    ele.bg1:SetActive(true)
                    ele.bg2:SetActive(false)
                else
                    ele.activeNode:SetActive(false)
                    ele.lockNode:SetActive(true)
                    ele.bg1:SetActive(false)
                    ele.bg2:SetActive(true)
                end
                ele.unLockLv.text = string.format(i18NStr.ACT_CL_PHASE ,phase_config[data.phase])
                ele.flag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeRivalHead",string.format("blazingsoul_head_boss_%s_%s",self.challenge_type,data.phase))
            else
                v:SetActive(false)
            end
        end
        --根据之前的记录对比，是否有升级
        --if self.pre_arena_level ~= nil and self.pre_arena_level ~= arena_data.level then
        if arena_data.level ~= nil and self.pre_arena_level ~= nil and self.pre_arena_level ~= arena_data.level then
            SoundManager.Play(EnumDefine.SoundName.GameResultSingleSpecialFan, SoundType.UI)
            --
            GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "e2d_blazingsoul_upgrade", self.uiElemsBinder.center, 1, Vector3.zero, Vector3.one)
        end
        self.pre_arena_level = arena_data.level
    end
   
end
-- 10021

function M:OnClickRoleInfoMask()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.roleInfoMask:SetActive(false)
end

function M:OnClickRoleInfo()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.roleInfoMask:SetActive(true)
    local home_data = self.challengeModel:GetMainPageData()
    local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.roleInfoMask)
    if home_data then
        ele.roleLv.text = home_data.level

        if home_data.level >= 50 then
            ele.expVal.text = i18NStr.ACT_ROLE_FULL_LV
        else
            ele.expVal.text = string.format("%s/%s", home_data.levelUpHasExp,home_data.levelUpNeedExp)
        end

        if self.challenge_type == 0 then
            ele.stageB.text = string.format(i18NStr.ACT_CL_ROLE_STAGE,"B",5)
            ele.stageA.text = string.format(i18NStr.ACT_CL_ROLE_STAGE,"A",10)
            ele.stageS.text = string.format(i18NStr.ACT_CL_ROLE_STAGE,"S",15)
        else
            ele.stageB.text = string.format(i18NStr.ACT_CL_ROLE_STAGE,"B",20)
            ele.stageA.text = string.format(i18NStr.ACT_CL_ROLE_STAGE,"A",30)
            ele.stageS.text = string.format(i18NStr.ACT_CL_ROLE_STAGE,"S",40)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.bubbleContent.text = i18NStr.ACT_CL_ARENA_BUBBLE
    uiElemsBinder.challengeUpate.text = string.format(i18NStr.ACT_CL_UPDATE,"5：00")
end

return M
