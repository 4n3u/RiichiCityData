--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/30 15:22:23
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local ChildView = {
    Shop = UISubViewDef.ActivityChallengeShop,
    Task = UISubViewDef.ActivityChallengeTask,
    House = UISubViewDef.ActivityChallengeHouse,
    Arena = UISubViewDef.ActivityChallengeArena,
    Role = UISubViewDef.ActivityChallengeRole,
    Talent = UISubViewDef.ActivityChallengeTalent
}

local JumpTo = {
    Shop = 4,

}


local ArenaType = {
    Duel = 0,
    Glory = 1
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.challengeModel = GameModules.ModelMgr:GetModel(EModelType.ChallengeModel)
    self.activity_data = nil
    self.activity_id = nil
    self.count_timer = nil
    self.refresh_ex_show = false
    self.is_activity_end = false
end

function M:OnShow(activity_data,jump_to,select_tab)
    self.timerTable = TimerTable.new()
    self.activity_data = activity_data or {}
    self.activity_id = self.activity_data.activityId
    self.uiElemsBinder.activityEnd.text = self:GetActEndTimeDesc()
    self.challengeModel:arenaMainPageInfo(self.activity_id)
    self.activityModel:activityList()
    self:IsGloryOpen()
    --检测是否有未完成的战斗， 直接进入
    local unfinished_room = self.challengeModel:GetUnFinishInfo()
    if unfinished_room ~= nil and unfinished_room.has then
        self.challengeModel:arenaInfo(self.activity_id, unfinished_room.type)
    end
    self:PlayActMusic()
    if jump_to == JumpTo.Shop then
        self:OnClickShop(nil,select_tab)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.houseBtn,self.OnClickHouse)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shopBtn,self.OnClickShop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.taskBtn,self.OnClickTask)
    UITools.AddSelfClickHandle(self,uiElemsBinder.arenaBtn,self.OnClickArena)
    UITools.AddSelfClickHandle(self,uiElemsBinder.gloryBtn,self.OnClickGlory)
    UITools.AddSelfClickHandle(self,uiElemsBinder.talentBtn,self.OnClickTalent)
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleBtn,self.OnClickRole)
    UITools.AddSelfClickHandle(self,uiElemsBinder.actionTipBtn,self.OnClickActionTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipContentNode,self.OnClickTipContentNode) 

    ----NET EVENT
    Event.AddSelfListener(self, NetEvt.arenaMainPageInfo, self.OnArenaMainPageInfo)
    Event.AddSelfListener(self, NetEvt.arenaActPointsGainConfig, self.OnArenaActPointsGainConfig)

    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.arenaInfo, self.OnArenaInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.activityModel:activityList()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self:StopCountTimer()
end

----------------------------------BTN_EVENT-----------------------------

function M:PlayActMusic()
    local bg_name = "bgm_lizhi_challenge"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end     
end

function M:GetActivityData()

    return self.activity_data
end

function M:GetActivityId()
    return self.activity_id
end

function M:GetActEndTimeDesc()
    if self.activity_data then
        local cur_time = self:GetCurTime()
        if cur_time >= self.activity_data.endTime then
            local time_str = os.date("%Y/%m/%d  %H:%M", self.activity_data.receiveEndTime)
            return string.format("%s：%s",i18NStr.ACTIVITY_EX_TIME,time_str)
        else

            local time_str = os.date("%Y/%m/%d  %H:%M", self.activity_data.endTime)
            return string.format(i18NStr.ACT_CL_END_TIME,time_str)
        end
    end
    return ""
end

function M:IsGloryOpen()
    local main_page_data = self.challengeModel:GetMainPageData()
    local cur = self:GetCurTime()
    if cur and main_page_data and main_page_data.gloryOpenTime then
       return cur >= main_page_data.gloryOpenTime
    end
    return false
end

function M:GetGloryOpenTimeDesc()
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data then
        local time_stamp = main_page_data.gloryOpenTime
        local m = tonumber(os.date("%m", time_stamp))
        local d = tonumber(os.date("%d", time_stamp))
        local time_str = string.format(i18NStr.ACT_CL_OPEN_DATE,m,d)
        return time_str
    end
    return ""
end


function M:GetRoleLevel()
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data then
        return main_page_data.level
    end
    return 0
end

function M:RefreshGloryOpenState()
    local uiElemsBinder = self.uiElemsBinder
    if self:IsGloryOpen() then
        uiElemsBinder.arenaOpenTxt.text = i18NStr.ACT_CL_HAS_OPEN
    else
        uiElemsBinder.arenaOpenTxt.text = self:GetGloryOpenTimeDesc()
    end
end

function M:GetCurTime()
    if self.curTime then
        return self.curTime
    end
    return self.activity_data.currentTime
end

function M:OnClickClose()
    self:Close()
end

--任务
function M:OnClickTask()
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    self:ShowChildView(uiElemsBinder.childNode,ChildView.Task)
    uiElemsBinder.currencyBar:SetActive(false)
end

--黑市
function M:OnClickShop(go,shop_type)
    local uiElemsBinder = self.uiElemsBinder
    self:ShowChildView(uiElemsBinder.childNode,ChildView.Shop,shop_type)
    uiElemsBinder.currencyBar:SetActive(true)
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data then
        main_page_data.shopRedPoint = false
        self:RefreshRedPoint()
    end
end

--家
function M:OnClickHouse()
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    self:ShowChildView(uiElemsBinder.childNode,ChildView.House)
    uiElemsBinder.currencyBar:SetActive(false)
end

--擂台
function M:OnClickArena()
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end

    if self:IsExchangeTime() then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    self:ShowChildView(uiElemsBinder.childNode,ChildView.Arena,ArenaType.Duel)
    uiElemsBinder.currencyBar:SetActive(true)
    csharp.PlayerPrefs.SetInt(PrefsKey.challenge_view_type,0)
    main_page_data.duelArenaRedPoint = false
    self:RefreshRedPoint()
end

function M:OnClickGlory()
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    if self:IsExchangeTime() then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return 
    end
    if self:IsGloryOpen() then
        local uiElemsBinder = self.uiElemsBinder
        self:ShowChildView(uiElemsBinder.childNode,ChildView.Arena,ArenaType.Glory)
        uiElemsBinder.currencyBar:SetActive(true)
        csharp.PlayerPrefs.SetInt(PrefsKey.challenge_view_type,1)
        main_page_data.gloryArenaRedPoint = false
        self:RefreshRedPoint()
    else
        CommonHelper.ShowTips(i18NStr.ACT_CL_GLORY_NOT_OPEN)
    end
end

--角色
function M:OnClickRole()
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    self:ShowChildView(uiElemsBinder.childNode,ChildView.Role)
end

--天赋
function M:OnClickTalent()
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    self:ShowChildView(uiElemsBinder.childNode,ChildView.Talent) 
end

--tip
function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityChallengeTip,i18NStr.ACT_CL_TOTAL_TIP_TITLE,i18NStr.ACT_CL_TOTAL_TIP_CONTENT)
end

function M:OnClickActionTip()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tipContentNode:SetActive(true)
    local action_point_data = self.challengeModel:GetActionPointData()
    if action_point_data then
        self:OnArenaActPointsGainConfig()
    else
        self.challengeModel:arenaActPointsGainConfig(self.activity_id)
    end
end

function M:OnClickTipContentNode()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tipContentNode:SetActive(false)
end

function M:OnClickHome()
    self:Close()
end

function M:ShowCurrencyBar()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyBar:SetActive(true)
end

function M:HideCurrencyBar()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyBar:SetActive(false)
end

----------------------------------OTHER_EVENT-----------------------------

--刷新货币
function M:RefreshCurrency()
    local ele = CommonHelper.GetUIElemBinder(self.uiElemsBinder.currencyBar)
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data then
        ele.actionNum.text = main_page_data.actPoints
        ele.arenaNum.text = main_page_data.duelCoins
        ele.gloryNum.text = main_page_data.gloryCoins
    end
end

--刷新角色信息
function M:RefreshRoleInfo()
    local uiElemsBinder = self.uiElemsBinder
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data then
        local val = main_page_data.levelUpHasExp / main_page_data.levelUpNeedExp 
        --满级拉满进度
        if main_page_data.level >= 50 then
            val = 1
        end
        uiElemsBinder.roleLevel.text = main_page_data.level
        uiElemsBinder.slider.fillAmount = val
    end
end

--刷新红点
function M:RefreshRedPoint()

    local uiElemsBinder = self.uiElemsBinder
    local main_page_data =  self.challengeModel:GetMainPageData()
    if main_page_data then
        uiElemsBinder.houseRedPoint:SetActive(main_page_data.homeRedPoint)
        uiElemsBinder.shopRedPoint:SetActive(main_page_data.shopRedPoint)
        uiElemsBinder.taskRedPoint:SetActive(main_page_data.taskRedPoint)
        uiElemsBinder.arenaRedPoint:SetActive(main_page_data.duelArenaRedPoint)
        uiElemsBinder.gloryRedPoint:SetActive(main_page_data.gloryArenaRedPoint)
        uiElemsBinder.talentRedPoint:SetActive(main_page_data.talentRedPoint)
    end
end

function M:IsExchangeTime()

    return self.refresh_ex_show
end

function M:IsActivityEnd()

    return self.is_activity_end
end

function M:OnActivityList(data,req_data)
    local data = self.activityModel:GetAimActivity(18001)
    if data then
        self.activity_data = data
        -- self.activity_data.currentTime = self.activity_data.receiveEndTime - 10
        self:StartCountDown()
    else
        self:ShowActEndNotice()
    end
end

function M:OnArenaMainPageInfo(data,req_data)
   self:RefreshCurrency()
   self:RefreshRoleInfo()
   self:RefreshRedPoint()
   self:RefreshGloryOpenState()
end

function M:OnArenaActPointsGainConfig(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local action_point_data = self.challengeModel:GetActionPointData()
    if action_point_data then

        local four = {
            [1] = {[1] = {},[2] = {}},
            [2] = {[1] = {},[2] = {}},
            [3] = {[1] = {},[2] = {}},
            [4] = {[1] = {},[2] = {}}
        }
        local three = {
            [1] = {[1] = {},[2] = {}},
            [2] = {[1] = {},[2] = {}},
            [3] = {[1] = {},[2] = {}},
        }

        for k,v in pairs(action_point_data) do
            if v.playerCount == 4 then
                four[v.rank][v.round] = v
            else
                three[v.rank][v.round] = v
            end
        end

        local str4 = i18NStr.ACT_CL_POINT_TIT_4.."\n"
        for k = 1,4 do
            local v = four[k]
            str4 = str4..string.format(i18NStr.ACT_CL_POINT_DES,k,v[1].points,v[2].points).."\n"
        end

        local str3 = "\n"..i18NStr.ACT_CL_POINT_TIT_3.."\n"
        for k = 1,3 do
            local v= three[k]
            str3 = str3..string.format(i18NStr.ACT_CL_POINT_DES,k,v[1].points,v[2].points).."\n"
        end
        uiElemsBinder.tipContent.text = str4..str3
    end
end

function M:StartCountDown()
    if not self.is_activity_end then
        local aim_act = self.activityModel:GetAimActivity(18001)
        if aim_act then
            self:StopCountTimer()
            self.curTime = aim_act.currentTime
            self.count_timer = self.timerTable:Append(function()
                self.curTime = self.curTime + 1
                if self.curTime >= aim_act.endTime then
                    if self.refresh_ex_show == false then
                        self.uiElemsBinder.activityEnd.text = self:GetActEndTimeDesc()
                        self.challengeModel:arenaMainPageInfo(self.activity_id)
                    end
                    self.refresh_ex_show = true
                end
                if self.curTime >= aim_act.receiveEndTime then
                    self.is_activity_end = true
                    self:StopCountTimer()
                    self:ShowActEndNotice()
                end
            end,1,-1)
        end
    end
end

function M:StopCountTimer()

    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:ShowActEndNotice()

    if UIHelper.IsViewShow(UIViewDef.ActivityChallengeRivalInfo) then
        UIHelper.HideView(UIViewDef.ActivityChallengeRivalInfo)
    end
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    self:Close()
end

function M:OnArenaInfo()
    local unfinished_room = self.challengeModel:GetUnFinishInfo()
    if unfinished_room ~= nil and unfinished_room.has then
        local arena_data = self.challengeModel:GetArenaData(unfinished_room.type)
        if arena_data then
            for _, data in ipairs(arena_data.bossConfigList) do
                if data.phase == unfinished_room.bossPhase then
                    UIHelper.ShowView(UIViewDef.ActivityChallengeBattle, self.activity_data, data, unfinished_room.type)
                    break
                end
            end
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.roleName.text = i18NStr.role_name_20003
    uiElemsBinder.talentTxt.text = i18NStr.ACT_CL_TALENT
    uiElemsBinder.actionGet.text = i18NStr.ACT_CL_ACTION_GET


    local pos = Vector3.New(88.3,-55.7,0)
    local lan = LocalizationUtil.GetLanguage()
    if lan == LanguageType.English then
        pos = Vector3.New(69.4,-58,0)
    elseif lan == LanguageType.Korean then
        pos = Vector3.New(86.9,-55.3,0)
    elseif lan == LanguageType.ChineseTraditional then
        pos = Vector3.New(53.8,-61.5,0)
    end
    uiElemsBinder.arenaOpenTxt.gameObject:GetComponent("RectTransform").anchoredPosition = pos
end

return M
