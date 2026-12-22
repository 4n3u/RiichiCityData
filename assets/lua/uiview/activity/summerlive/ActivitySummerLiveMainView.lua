--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/30 10:33:05
    Comment: 
]]

local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local BarrageItem = require "UIView/Activity/SummerLive/BarrageItem"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIListView = require "UIView/Common/UIListView"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)
local tab_clolors = {

    Color.New(31/255, 68/255, 88/255, 1),
    Color.New(255/255, 249/255, 167/255, 1),
}

--主播列表
local role_infos = {
    [1] = {roleId = 10013,skinId = 1001303,index = 1},
    [2] = {roleId = 10014,skinId = 1001402,index = 2},
    [3] = {roleId = 10015,skinId = 1001502,index = 3},
    [4] = {roleId = 10009,skinId = 1000904},index = 4, 
    ---
    [10013] = {roleId = 10013,skinId = 1001303,index = 1},
    [10014] = {roleId = 10014,skinId = 1001402,index = 2},
    [10015] = {roleId = 10015,skinId = 1001502,index = 3},
    [10009] = {roleId = 10009,skinId = 1000904,index = 4}, 
}

local role_offset_cfg = {
    [10013] = {x = 192,y = 38},
    [10014] = {x = 180, y = 38},
    [10015] = {x= 112,y = 38},
    [10009] = {x = 152,y = 38},
}

local barrage_speed = {
    [1] = 2,
    [2] = 2.5,
    [3] = 2.8,
    [4] = 2,
    [5] = 3,
    [6] = 3.1,
    [7] = 2.9,
    [8] = 3.2
}

local rank_colors = {
    [1] = "<color=#357eeb>%s</color>",
    [2] = "<color=#223561>%s</color>",
    [3] = "<color=#223561>%s</color>",
    [4] = "<color=#223561>%s</color>",
}

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%m/%d", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)

    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activitySummerLiveTaskView = nil
    self.activitySummerLiveRewardView = nil
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.mainContent:SetActive(true)
    uiElemsBinder.taskContent:SetActive(false)
    uiElemsBinder.rewardContent:SetActive(false)

    self.rank_tabs = MultiToggleComp.new(uiElemsBinder.rank_tabs, 1, tab_clolors, self.OnTabChange, self)

    self.fan_list =  UIListView.new(uiElemsBinder.fanList, self.OnInitFanItem, self.OnUpdateFanItem, self)
    self.anchor_list = UIListView.new(uiElemsBinder.anchorList, self.OnInitAnchorItem, self.OnUpdateAnchorItem, self)
    self.reward_list = UIListView.new(uiElemsBinder.rewardList, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
    ---角色切换滚动
    self.roll_swipe = UIListView.new(uiElemsBinder.roleRollListView, self.OnInitRollItem, self.OnUpdateRollItem, self)
    self.roll_swipe:SetCenterOnFun(uiElemsBinder.roleRollSwipe, self.OnRollCenterOn)

    --弹幕轨道
    self.barrage_list = {
        [1] = {},
        [2] = {},
        [3] = {},
        [4] = {},
        [5] = {},
        [6] = {},
        [7] = {},
        [8] = {}
    }
    self.screenW = 1920
    self.screenH = 1080

    --models
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.prefabLoader = PrefabLoader.new()

    --当前主播id
    self.cur_live_role_id =  10013
    self.roleGo = nil
    self.need_change_role = false
    self.isFistEnter = true
    self.rank_select_tab = 1
    ---
    self.bubbleShowTimer = nil
    self.resetShowTimer = nil
    self.curSelectIdx = 1
    self.barrageIdx = 1
    self.barrageContents = {}
    self.activity_id = 61001
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID() 
    self.addTimer = nil 
    self.curTime = 0
    self.refresh_ex_show = false
    self.is_activity_end = false 
    self.sendGiftList = {}
    self.sendGiftBubbleIndex = nil
    self.rank_is_open = false
    self.my_user_name = ""
end

function M:OnShow(activity_data)
    self.timerTable = TimerTable.new()
    self.countDownTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    --活动数据
    self.activity_id = activity_data.activityId
    self.activity_data = activity_data
    self.curTime = self.activity_data.currentTime
    local last_id = activity_data.liveActivity.lastLiveId
    local is_first_enter = false
    local is_enter_end = activity_data.liveActivity.receiveEndAward
    local is_ex_time = activity_data.currentTime >= activity_data.endTime

    if self.summerLiveModel:GetLastLiveId() == nil then
        if last_id == 0 then
            self.cur_live_role_id = self:GetRandomRoleId()
            is_first_enter = true
        else
            self.cur_live_role_id = last_id
        end
        self.summerLiveModel:SetLastLiveId(self.cur_live_role_id)
        self.curSelectIdx = role_infos[self.cur_live_role_id].index
    else
        self.cur_live_role_id =  self.summerLiveModel:GetLastLiveId()
        self.curSelectIdx = role_infos[self.cur_live_role_id].index
    end

    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    self.my_user_name = user_base_data.nickname

    self.activitySummerLiveTaskView = self:CreateChildView(nil, UISubViewDef.ActivitySummerLiveTask, uiElemsBinder.taskContent)
    self.activitySummerLiveRewardView = self:CreateChildView(nil, UISubViewDef.ActivitySummerLiveReward, uiElemsBinder.rewardContent)
    self.rank_tabs:SetSelect(1)

    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.barrageContentRtf)
    self.screenW = uiElemsBinder.barrageContentRtf.rect.width
    self.screenH = uiElemsBinder.barrageContentRtf.rect.height
    --
    self:RefreshMaskImg()
    self:RefreshCurLivingRole()
    self.roll_swipe:UpdateListData({1,2,3})
    self.roll_swipe:SmoothScrollTo(2)
    --log
    self:RefreshLiveEndTime()
    --请求主播信息
    local lang = LocalizationUtil.GetLanguageCode()
    self.summerLiveModel:liveDetail(self.activity_id,self.cur_live_role_id,lang,true)
    --请求活动数据

    self.activityModel:activityList()
    if is_first_enter then
     
        UIHelper.ShowView(UIViewDef.ActivitySummerLiveStart)
    end

    if not is_enter_end and is_ex_time and not is_first_enter then
       UIHelper.ShowView(UIViewDef.SummerLiveSettlement,self.activity_data)
    end
    --请求红点
    self.summerLiveModel:liveRedPoint(self.activity_id)

    if self.summerLiveModel:GetIsViewLiveMenu() == false then
        uiElemsBinder.menuRedPoint:SetActive(true)
    else
        uiElemsBinder.menuRedPoint:SetActive(false)
    end

    local circle_text = get_time_desc2(self.activity_data.startTime).."-"..get_time_desc2(self.activity_data.endTime)
    uiElemsBinder.circleDesc.text = i18NStr.STAR_LIVE_CALC_CYCLE.. string.format("<color=#ef502b>%s</color>",circle_text) 
    uiElemsBinder.exCircle.text = i18NStr.STAR_LIVE_CALC_CYCLE..circle_text
    self:userLiveRank()
    self:OnClickRank()
    self:PlaySummerBgMusic()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    ---
    UITools.AddSelfClickHandle(self,uiElemsBinder.taskBtn,self.OnClickTask)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rewardBtn,self.OnClickReward)
    UITools.AddSelfClickHandle(self,uiElemsBinder.dessertBtn,self.OnClickDessert)
    ---
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.focusBtn,self.OnClickFocus)
    UITools.AddSelfClickHandle(self,uiElemsBinder.focusedBtn,self.OnClickFocused)
    ---
    UITools.AddSelfClickHandle(self,uiElemsBinder.menuBtn,self.OnClickMenu)
    UITools.AddSelfClickHandle(self,uiElemsBinder.barrageOnBtn,self.OnClickBarrageOn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.barrageOffBtn,self.OnClickBarrageOff)
    
    UITools.AddSelfClickHandle(self,uiElemsBinder.rankClickEvent,self.OnClickRankClickEvent)
    ---
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleEvent,self.OnClickRoleEvent)
    ---
    UITools.AddSelfClickHandle(self,uiElemsBinder.giftBtn,self.OnClickGift)
    ---
    UITools.AddSelfClickHandle(self,uiElemsBinder.rankBtn,self.OnClickRank)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rankHideBtn,self.OnClickRankHide)

    UITools.AddSelfClickHandle(self,uiElemsBinder.roleMenu,self.OnClickCloseRoleMenu)
    UITools.AddSelfClickHandle(self,uiElemsBinder.sendGift,self.OnClickCloseGift)

    UITools.AddSelfClickHandle(self,uiElemsBinder.sendBtn,self.OnClickSendBarrage)

    UITools.AddSelfClickHandle(self,uiElemsBinder.rankBg,self.OnClickRankBg)
    UITools.AddSelfClickHandle(self,uiElemsBinder.ruleDescTipBtn,self.OnClickRuleDescTip)


    for idx, roleItem in ipairs(uiElemsBinder.live_roles or {}) do
        --顺便设置头像
        local ele = CommonHelper.GetUIElemBinder(roleItem)
        local role_info = role_infos[idx]
        ele.roleImg.sprite = UIHelper.LoadHeadSimple(role_info.roleId, role_info.skinId,nil, self.uiResLoaderCmptCache)
        ele.liveStateTxt.text = i18NStr.STAR_LIVE_ING
         UITools.AddSelfClickHandle(self,roleItem,self.OnClickLiveRole,idx)
    end

    for idx,giftItem in ipairs(uiElemsBinder.gift_list or {}) do
        UITools.AddSelfClickHandle(self,giftItem.gameObject,self.OnClickGiftItem,idx)
    end
    UITools.AddSelfClickHandle(self,uiElemsBinder.totalBtn,self.OnClickTotal)

    -------------------------NET_EVENT
    Event.AddSelfListener(self, InternalEvt.liveGiveGift, self.liveGiveGift)
    Event.AddSelfListener(self, InternalEvt.focusLive, self.focusLive)
    Event.AddSelfListener(self, InternalEvt.cancelFocus, self.cancelFocus)
    Event.AddSelfListener(self, InternalEvt.pushChatting, self.pushChatting)
    Event.AddSelfListener(self, InternalEvt.liveDetail, self.liveDetail)
    Event.AddSelfListener(self,InternalEvt.hallBgChange,self.OnChangeBg)
    --粉丝榜
    Event.AddSelfListener(self, InternalEvt.userLiveRank, self.userLiveRank)
    Event.AddSelfListener(self, InternalEvt.liveRank,self.liveRank)
    Event.AddSelfListener(self, InternalEvt.rankAward,self.rankAward)
    --活动列表
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    --红点
    Event.AddSelfListener(self, InternalEvt.liveRedPoint,self.liveRedPoint)
    Event.AddSelfListener(self, InternalEvt.summerLiveGameExit, self.OnSummerLiveGameExit)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.barrage_list ~= nil then
        for k,v in pairs(self.barrage_list or {}) do
            for idx,item in pairs(v or {}) do
                item:Destory()
            end
        end
    end
    self:ReplayBgMusic()
    --请求一次活动列表
    self.activityModel:activityList()
end


function M:RefreshMaskImg()
    local uiElemsBinder = self.uiElemsBinder
    local curDateTime = csharp.DateTime.Now
    local res_name = "activity_starlivesummer_home_bg"
    local Hour = curDateTime.Hour
    if Hour <= 7 or Hour >= 19 then
        res_name = res_name .. "_night"
    end
    uiElemsBinder.maskImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySLStart", res_name)
end


function M:OnChangeBg(res_name,is_night)

    local rec = "activity_starlivesummer_home_bg"
    if is_night then
        rec = rec.. "_night"
    end
    self.uiElemsBinder.maskImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySLStart", rec)
end

function M:ReplayBgMusic()
    GameHelper.PlayDefaultBGM()
end

function M:PlaySummerBgMusic()

    local bg_name = "bgm_hall_summerDay"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_summerLive, bg_name, SoundType.back, true)
    end  
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    self:CleanAddTimer()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.countDownTable ~= nil then
        self.countDownTable:Clear()
        self.countDownTable = nil
    end

    self:StopBubbleTimer()
    self:StopResetTimer()
end
function M:GetCurTime()

    return self.curTime
end

function M:OnClickClose()
    self:Close()
end

function M:CleanAddTimer()
    if self.addTimer ~= nil then
        self.addTimer:Stop()
        self.addTimer = nil
    end
end

function M:StopResetTimer()

    if self.resetShowTimer then
        self.resetShowTimer:Stop()
        self.resetShowTimer = nil
    end
end

function M:StopBubbleTimer()
    if self.bubbleShowTimer then
        self.bubbleShowTimer:Stop()
        self.bubbleShowTimer = nil
    end
end

--是否是兑换时间（任务不能再继续了）
function M:IsExchangeTime()

    return self.refresh_ex_show
end

--是否活动完整结束了
function M:IsActivityEnd()
    return self.is_activity_end
end

function M:ShowWelcome()
    local uiElemsBinder = self.uiElemsBinder
    local is_exchange_time = self.curTime >= self.activity_data.endTime
    local str_key = string.format("STAR_LIVE_ENTER_%s",self.cur_live_role_id)
    if is_exchange_time then
        str_key = string.format("STAR_LIVE_END_%s",self.cur_live_role_id)
    end
    local content = string.format(i18NStr[str_key],self.my_user_name)
    uiElemsBinder.bubble:SetActive(true)

    uiElemsBinder.bubbleContent.text = content
    if self.bubbleShowTimer ~= nil then
        self.bubbleShowTimer:Stop()
        self.bubbleShowTimer = nil
    end

    local ele = CommonHelper.GetUIElemBinder(self.roleGo)
    if is_exchange_time then

        if self.cur_live_role_id == 10013 then
            ele.skeleton.Skeleton:SetSkin("haixiu")
        elseif self.cur_live_role_id == 10014 then
            ele.skeleton.Skeleton:SetSkin("weixiao")
        elseif self.cur_live_role_id == 10015 then
            ele.skeleton.Skeleton:SetSkin("xingfeng")
        elseif self.cur_live_role_id == 10009  then
            ele.skeleton.Skeleton:SetSkin("weixiao")
        end
    else
        ele.skeleton.Skeleton:SetSkin("weixiao")
    end

    SoundManager.PlayWithPathByRole("summerLive","huanying_"..self.cur_live_role_id,SoundType.RoleAct,self.cur_live_role_id)
    ele.skeleton.Skeleton:SetSlotsToSetupPose()
    self.bubbleShowTimer = self.timerTable:Append(function()
        uiElemsBinder.bubble:SetActive(false)
        ele.skeleton.Skeleton:SetSkin("Normal")
        ele.skeleton.Skeleton:SetSlotsToSetupPose()
    end,5.8,1)
end

--获取当前的主播id
function M:GetCurLiveRoleId()
    return self.cur_live_role_id
end
 
function M:GetShowRoleId()

    if  role_infos[self.cur_live_role_id].skinId == 0 then
        return role_infos[self.cur_live_role_id].roleId
    else
        return role_infos[self.cur_live_role_id].skinId
    end
    return self.cur_live_role_id
end

function M:GetPrefabLoader()

    return self.prefabLoader
end

--获取上一次的主播id
function M:GetRandomRoleId()
    --随机一个主播
    LuaUtil.UpdateRandomSeed()
    local random_index = math.random(1,4)
    return role_infos[random_index].roleId
end

function M:OnTabChange(idx, pre_select_idx)

    local uiElemsBinder = self.uiElemsBinder
    if idx == 1 then
        uiElemsBinder.fanObj:SetActive(true)
        uiElemsBinder.anchorObj:SetActive(false)
        uiElemsBinder.rewardObj:SetActive(false)

        if self.rank_select_tab ~= 1 then
            self.summerLiveModel:userLiveRank(self.activity_id,0,99)
        end
        
    elseif idx == 2 then
        uiElemsBinder.fanObj:SetActive(false)
        uiElemsBinder.anchorObj:SetActive(true)
        uiElemsBinder.rewardObj:SetActive(false)
        --主播总榜
        if self.rank_select_tab ~= 2 then
            self.summerLiveModel:liveRank(self.activity_id)
        end
      
    elseif idx == 3 then
        uiElemsBinder.fanObj:SetActive(false)
        uiElemsBinder.anchorObj:SetActive(false)
        uiElemsBinder.rewardObj:SetActive(true)
        self.summerLiveModel:rankAward(self.activity_id)  
    end
    self.rank_select_tab = idx
end

function M:OnClickTask()

    CommonHelper.GameFlowLog("activity_live_quests_click")
    if self.is_activity_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self:Close()
        return 
    end

    local uiElemsBinder = self.uiElemsBinder
    if not self.activitySummerLiveTaskView.IsShow then
        self.activitySummerLiveTaskView:Show()
    else
        uiElemsBinder.taskContent:SetActive(true)
        self.activitySummerLiveTaskView:RefreshShow()
    end
    uiElemsBinder.rewardContent:SetActive(false)
    uiElemsBinder.mainContent:SetActive(false)
    uiElemsBinder.topBar:SetActive(true)
end

function M:OnClickReward()
    CommonHelper.GameFlowLog("activity_live_rewards_click")
    if self.is_activity_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self:Close()
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    local live_id = self.cur_live_role_id
    local live_data = self.summerLiveModel:GetSummerLiveData(live_id)
    if not self.activitySummerLiveRewardView.IsShow then
        self.activitySummerLiveRewardView:Show(live_data.round)
    else
        self.activitySummerLiveRewardView:RefreshShow(live_data.round)
        uiElemsBinder.rewardContent:SetActive(true)
    end
    uiElemsBinder.taskContent:SetActive(false)
    uiElemsBinder.mainContent:SetActive(false)
    uiElemsBinder.topBar:SetActive(true)
end

function M:OnClickDessert()
    CommonHelper.GameFlowLog("activity_live_game_click")
    if self.is_activity_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self:Close()
        return 
    end
    UIHelper.ShowView(UIViewDef.ActivitySummerLiveGame,self.activity_id)
end

function M:ShowMainContent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.mainContent:SetActive(true)
    uiElemsBinder.topBar:SetActive(true)
    --播放夏日bgm
    self:PlaySummerBgMusic()
end

function M:OnClickTip()
    
    UIHelper.ShowView(UIViewDef.ActivitySummerTip,i18NStr.STAR_ACT_RULE_ALL)
end

--关注
function M:OnClickFocus()

    local activityId = self.activity_data.activityId
    local liveId = self.cur_live_role_id
    self.summerLiveModel:focusLive(activityId,liveId)
end

function M:OnClickFocused()
    local activityId = self.activity_id
    local liveId = self.cur_live_role_id
    self.summerLiveModel:cancelFocus(activityId,liveId)
end

function M:OnClickMenu()
    local uiElemsBinder = self.uiElemsBinder
    local state = uiElemsBinder.roleMenu.activeSelf
    uiElemsBinder.roleMenu:SetActive(not state)
    if self.summerLiveModel:GetIsViewLiveMenu() == false then
        self.summerLiveModel:SetDoneViewLiveMenu()
        self.summerLiveModel:liveRedPoint(self.activity_id)
    end
    uiElemsBinder.menuRedPoint:SetActive(false)
end

function M:OnClickBarrageOn()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.barrageContentRtf.gameObject:SetActive(true)
    uiElemsBinder.liveEndTimeTxt.transform.parent.gameObject:SetActive(false)
    uiElemsBinder.barrageOffBtn:SetActive(true)
    uiElemsBinder.barrageOnBtn:SetActive(false)
    uiElemsBinder.barrageNode:SetActive(true)
    uiElemsBinder.barrageNodeAnim:Play("BarrageNodeAnimation")
    CommonHelper.GameFlowLog("activity_live_barrage_click")
    local all_channel_nil = function()
        for k,v in pairs(self.barrage_list or {}) do
            if v and #v > 0 then
                return false
            end
        end
        return true
    end

    if all_channel_nil() == true then
        self:CreateBarrage()
    else
        for _,item in pairs(self.barrage_list or {}) do
            for idx,v in pairs(item) do
                v:StartRoll()
            end
        end
    end
    --隐藏入口按钮
    uiElemsBinder.mainContentAnim:Play("MainContent_Close_vfx_Anima")
    CommonHelper.ShowTips(i18NStr.STAR_BARRAGE_ON)
end


function M:OnClickBarrageOff()
    CommonHelper.GameFlowLog("activity_live_barrage_click")
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.barrageContentRtf.gameObject:SetActive(false)
    uiElemsBinder.liveEndTimeTxt.transform.parent.gameObject:SetActive(true)
    uiElemsBinder.barrageOffBtn:SetActive(false)
    uiElemsBinder.barrageOnBtn:SetActive(true)
    uiElemsBinder.barrageNodeAnim:Play("BarrageNode_Close_vfx_Animation")
    for k,item in pairs(self.barrage_list or {}) do
        for idx,v in pairs(item or {}) do
            v:Destory()
        end
    end
    --开启入口
    uiElemsBinder.mainContentAnim:Play("MainContent_Open_vfx_Anima")
    CommonHelper.ShowTips(i18NStr.STAR_BARRAGE_OFF)
end

function M:OnClickRankClickEvent()

    local uiElemsBinder = self.uiElemsBinder
    if self.rank_is_open  then
        uiElemsBinder.rankAnim:Play("RankContent_close_vfx_Anima")
        uiElemsBinder.rankHideBtn:SetActive(false)    
    else
        uiElemsBinder.rankAnim:Play("RankContent_open_vfx_Anima")
        uiElemsBinder.rankHideBtn:SetActive(true)
    end
    self.rank_is_open  = not self.rank_is_open  
    self.rank_tabs:SetSelect(1)
    self:OnTabChange(1)
    local activity_id = self.activity_id
    if self.rank_select_tab == 1 then
        self.summerLiveModel:userLiveRank(activity_id,0,99)
    end
end

function M:OnClickGift()
    local uiElemsBinder = self.uiElemsBinder
    local state = uiElemsBinder.sendGift.activeSelf 
    uiElemsBinder.sendGift:SetActive(not state)
    uiElemsBinder.decPanel:SetActive(false)
    CommonHelper.GameFlowLog("activity_live_gift_click")
end

function M:OnClickRank()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.sendGift:SetActive(false)
    uiElemsBinder.decPanel:SetActive(false)
    
    if self.rank_is_open  then
        uiElemsBinder.rankAnim:Play("RankContent_close_vfx_Anima")
        uiElemsBinder.rankHideBtn:SetActive(false)    
    else
        uiElemsBinder.rankAnim:Play("RankContent_open_vfx_Anima")
        uiElemsBinder.rankHideBtn:SetActive(true)
        local activity_id = self.activity_id
        if self.rank_select_tab == 1 then
            --粉丝个人榜
            self.summerLiveModel:userLiveRank(activity_id,0,99)
        elseif self.rank_select_tab == 2 then
            -- 主播总榜
            self.summerLiveModel:liveRank(activity_id)
        end
    end
    self.rank_is_open  = not self.rank_is_open  
end

function M:OnClickCloseRoleMenu()

   local uiElemsBinder = self.uiElemsBinder
   uiElemsBinder.roleMenu:SetActive(false)
end

function M:OnClickCloseGift()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.sendGift:SetActive(false)
    uiElemsBinder.decPanel:SetActive(false)

end

function M:OnClickSendBarrage()
    local uiElemsBinder = self.uiElemsBinder
    local content = uiElemsBinder.inputField.text
    if content ~= "" and utf8.len(content) <= 20 then
        local activity_id = self.activity_id
        local lang = LocalizationUtil.GetLanguageCode()
        self.summerLiveModel:pushChatting(activity_id,self.cur_live_role_id,content,self.my_user_id,lang)
        uiElemsBinder.inputField.text = ""
    end
end

function M:OnClickRankBg()
end

function M:OnClickRuleDescTip(go)
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.decPanel.activeSelf then
        uiElemsBinder.decPanel:SetActive(false)
    else
        uiElemsBinder.decPanel:SetActive(true)
        uiElemsBinder.decPanel.transform.position = go.transform.position
    end
end

function M:OnClickRankHide()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.rankAnim:Play("RankContent_close_vfx_Anima")
    self.rank_is_open = false
    uiElemsBinder.rankHideBtn:SetActive(false)
end

--切换主播
function M:OnClickLiveRole(go,idx)
    local item = role_infos[idx]
    self.curSelectIdx  = idx
    if item and item.roleId ~= self.cur_live_role_id then
        self.cur_live_role_id = item.roleId
        self:RefreshCurLivingRole()

        --请求直播间数据
        local lang = LocalizationUtil.GetLanguageCode()
        local activity_id = self.activity_id
        self.summerLiveModel:liveDetail(activity_id,self.cur_live_role_id,lang,true)
    end 
end

function M:OnClickGiftItem(go,idx)
    
    local activity_id = self.activity_id
    local live_id = self.cur_live_role_id
    local live_data = self.summerLiveModel:GetSummerLiveData(live_id)
    local total_num = 0
    if live_data then
        total_num = live_data.coinNum
    end
    UIHelper.ShowView(UIViewDef.SendGift,activity_id,live_id,total_num,idx,go.transform.position)
end


function M:GetActivityData()
    return self.activity_data
end

---无限滚动切换角色---start
function M:OnInitRollItem(itemGo)
    local item_info = {}
    return item_info
end

function M:OnUpdateRollItem(item_info, data, data_idx)
end

function M:OnRollCenterOn(item_info, idx, pre_item_info)
    if self.need_change_role then
        if idx > 2 then
            self.curSelectIdx = self.curSelectIdx + 1
            if self.curSelectIdx > 4 then
                self.curSelectIdx = 1
            end
        else
            self.curSelectIdx = self.curSelectIdx - 1
            if self.curSelectIdx < 1 then
                self.curSelectIdx = 4
            end     
        end
        self.cur_live_role_id = role_infos[self.curSelectIdx].roleId  
        self:RefreshCurLivingRole()
        self.need_change_role = false
        self.roll_swipe:SmoothScrollTo(2)
        local lang = LocalizationUtil.GetLanguageCode()
        local activity_id = self.activity_id
        self.summerLiveModel:liveDetail(activity_id,self.cur_live_role_id,lang,true)
    end
    if self.isFistEnter == false then
        self.need_change_role = true
    end
    self.isFistEnter = false
end
---无限滚动切换角色---end

function M:OnInitFanItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateFanItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local fan_data = data
    elemsBinder.no1:SetActive(false)
    elemsBinder.no2:SetActive(false)
    elemsBinder.no3:SetActive(false)
    elemsBinder.rank.text = ""
    if fan_data.rank == 1 then
        elemsBinder.no1:SetActive(true)
    elseif fan_data.rank == 2 then
        elemsBinder.no2:SetActive(true)
    elseif fan_data.rank == 3 then
        elemsBinder.no3:SetActive(true)
    else
        elemsBinder.rank.text = tostring(fan_data.rank)
    end

    local color_format = rank_colors[4]
    if fan_data.rank <= 3 then
       color_format = rank_colors[fan_data.rank]
    end

    if fan_data.is_temp then
        elemsBinder.mask:SetActive(false)
        elemsBinder.noneRank.gameObject:SetActive(true)
        elemsBinder.noneRank.text = string.format("-------%s------",i18NStr.STAR_RANK_VR)
        elemsBinder.name.text = ""
        elemsBinder.score.text = ""
    else

        if fan_data.id == self.my_user_id then
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local user_base_data = playerModel:GetHomeUserBaseData(4)
            elemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(user_base_data.roleID, user_base_data.skinID,0, self.uiResLoaderCmptCache)
            elemsBinder.name.text =  string.format(color_format,user_base_data.nickname)  
        else
            elemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(fan_data.roleId, fan_data.skinId,0, self.uiResLoaderCmptCache)
            elemsBinder.name.text =  string.format(color_format,fan_data.nickname)  
        end

        elemsBinder.mask:SetActive(true)
        elemsBinder.noneRank.gameObject:SetActive(false)
        elemsBinder.score.text = string.format(color_format, fan_data.point)
    end
end

function M:OnInitAnchorItem(itemGo)

    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateAnchorItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local rank_data = data
    elemsBinder.rank.text = ""
    elemsBinder.no1:SetActive(false)
    elemsBinder.no2:SetActive(false)
    elemsBinder.no3:SetActive(false)
    if rank_data.rank == 1 then
        elemsBinder.no1:SetActive(true)
    elseif rank_data.rank == 2 then
        elemsBinder.no2:SetActive(true)
    elseif rank_data.rank== 3 then
        elemsBinder.no3:SetActive(true)
    else
        elemsBinder.rank.text = tostring(rank_data.rank)
    end
    local live_info = role_infos[rank_data.id]
    elemsBinder.liveRoleImg.sprite = UIHelper.LoadHeadSimple(live_info.roleId, live_info.skinId,0, self.uiResLoaderCmptCache)


    elemsBinder.score.text =  rank_data.point
    elemsBinder.name.text = i18NStr["role_name_"..rank_data.id]
    local top_user_data = rank_data.topuser
    elemsBinder.text.text = i18NStr.STAR_ONE_SUPPORT
 
    
  
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = playerModel:GetHomeUserBaseData(4)

    if top_user_data.id == 0 then
        elemsBinder.mask:SetActive(false)
        elemsBinder.userId.text =  i18NStr.STAR_RANK_VR
    else
        if top_user_data.id == self.my_user_id then
            elemsBinder.userId.text = user_base_data.nickname
            local use_model = playerModel:GetUseModel()
            elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(user_base_data.roleID, user_base_data.skinID,use_model, self.uiResLoaderCmptCache)
        else
            elemsBinder.userId.text = top_user_data.nickname
            elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(top_user_data.roleId, top_user_data.skinId,0, self.uiResLoaderCmptCache)
        end
        elemsBinder.mask:SetActive(true) 
    end

    if elemsBinder.frame then
        CommonHelper.SetAvatarFrame(top_user_data.profileFrameId,elemsBinder.frame.transform)
    end
end

function M:OnInitRewardItem(itemGo)

    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateRewardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    -- elemsBinder.rank.text = ""
    --奖励

    local reward_data = data
    if reward_data.type == 1 then
       elemsBinder.rank.text = string.format(i18NStr.STAR_LIVE_RANK_FORMAT_1,reward_data.startIdx,reward_data.endIdx)
    elseif reward_data.type == 2 then
        elemsBinder.rank.text = string.format(i18NStr.STAR_LIVE_RANK_FORMAT_2,reward_data.endIdx).."%"
    end
    for idx,item in pairs(elemsBinder.reward_list or {}) do
        
      if idx > #reward_data.awards then
          item:SetActive(false)
      else
         item:SetActive(true)
         local ele = CommonHelper.GetUIElemBinder(item)
         local award = reward_data.awards[idx]
         local itemId = award.itemId
         local item_cfg = Configuration.item_config[itemId]
         if item_cfg then
             ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
             ele.numTxt.text = award.count
             ele.icon:SetNativeSize()
             ele.avatarFrame:SetActive(false)
             ele.icon.gameObject:SetActive(true)
             local item_type = item_cfg.type
             if item_type == EnumDefine.ItemType.Tablecloth then
                 ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
             elseif item_type == EnumDefine.ItemType.SpecialEffect then
                 ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
             elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                 ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
             elseif item_type == EnumDefine.ItemType.AvatarFrame then
                 --头像框
                 ele.avatarFrame:SetActive(true)
                 ele.icon.gameObject:SetActive(false)
                 CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
             else
                 ele.icon.transform.localScale = cache_vec3:Set(0.6, 0.6, 0.6)
             end
         end
      end
    end
end

--是否进入弹幕模式
function M:IsBarrageMode()
    local uiElemsBinder = self.uiElemsBinder
    local act_ed =  uiElemsBinder.barrageContentRtf.gameObject.activeSelf
    return act_ed
end

---创建弹幕
function M:CreateBarrage(start)

    local live_data = self.summerLiveModel:GetSummerLiveData(self.cur_live_role_id)
    if live_data == nil then
        return 
    end
    local startIdx = start or 1
    self.barrageContents = live_data.chatwords or {}
    self.barrageIdx = 0
    local count =  math.min(20,#self.barrageContents)
    local uiElemsBinder = self.uiElemsBinder
    for i = startIdx,count do
        local item = UIHelper.GetChildObj(uiElemsBinder.barrageContentRtf.transform,uiElemsBinder.barrageItem,i)  
        local free_idx = self:get_free_channel_idx()
        local free_channel = self.barrage_list[free_idx]
        local pos = self:get_start_pos(free_idx)
        if pos then
            local bei = 1
            if csharp.Application.platform == csharp.RuntimePlatform.Android or  csharp.Application.platform == csharp.RuntimePlatform.IPhonePlayer then
               bei = 1.5
            end
            local speed = barrage_speed[free_idx] * bei
            local content = self.barrageContents[i]
            local bg = BarrageItem.new(item,content,pos,self.screenW,self.screenH,free_idx,speed,self.my_user_id,self)
            table.insert(free_channel,bg)
            bg:StartRoll()
            self.barrageIdx = self.barrageIdx + 1
        end
    end
end

function M:get_free_channel_idx()
    local num_list = {}
    for k,v in pairs(self.barrage_list or {}) do
        local item = {idx = k,len = #v}
        table.insert(num_list,item)
    end

    for k,v in pairs(num_list) do
        if v == 0 then
            return v.idx
        end
    end

    table.sort(num_list,function(a,b)

        local num_a = a.len
        local num_b = b.len
        
        if num_a > num_b then
            return false
        elseif num_a < num_b then
            return true
        elseif num_a == num_b then
            return a.idx < b.idx
        end
    end)
    return num_list[1].idx
end

function M:get_start_pos(free_idx)

    local items = self.barrage_list[free_idx]
    local aim = {x = -100000,tagret = nil}
    for k,v in pairs(items or {}) do
        if v then
            local pos = v:GetPos()
            if pos.x > aim.x then
                aim.x = pos.x
                aim.tagret = v
            end
        end
    end

    local randomX = math.random(100,250)
    if aim.tagret ~= nil then
        local endItem = aim.tagret
        local pos =  endItem:GetPos()
        local width = endItem:GetWidth()
        local offset = pos.x + width + randomX
        if offset < self.screenW then
            return Vector2.New(self.screenW + randomX,500 - free_idx * 100)
        end
        return Vector2.New(offset,500 - free_idx * 100)
    end
    return Vector2.New(self.screenW + randomX,500 - free_idx * 100)
end

--获取下一条弹幕的下标
function M:get_next_barrage_content_idx()
    local count = #self.barrageContents
    if self.barrageIdx >= count then
        self.barrageIdx = 0
    end
    self.barrageIdx = self.barrageIdx + 1
    return self.barrageIdx
end

function M:get_playing_barrage_count()

    local num = 0
    for k,v in pairs(self.barrage_list) do
        for _,item in pairs(v or {}) do
            if item then
                num = num + 1
            end
        end
    end
    return num   
end

function M:AppendBarrage(item)

    local total = self:get_playing_barrage_count()
    local uiElemsBinder = self.uiElemsBinder

    local free_idx = self:get_free_channel_idx()
    local free_channel = self.barrage_list[free_idx]
    local pos = self:get_start_pos(free_idx)
    if pos then
        local item = UIHelper.GetChildObj(uiElemsBinder.barrageContentRtf.transform,uiElemsBinder.barrageItem,total)
        local bei = 1
        if csharp.Application.platform == csharp.RuntimePlatform.Android or  csharp.Application.platform == csharp.RuntimePlatform.IPhonePlayer then
            bei = 1.5
        end
        local speed = barrage_speed[free_idx] * bei
        local bg = BarrageItem.new(item,"Hello World",pos,self.screenW,self.screenH,free_idx,speed,self)
        table.insert(free_channel,bg)
        bg:StartRoll()
    end
end

function M:ReEnterChannelPos(channel_idx)

    local pos = self:get_start_pos(channel_idx)
    local next_barrage_content_idx = self:get_next_barrage_content_idx()
    local content = self.barrageContents[next_barrage_content_idx]
    return pos,content
end

--刷新正在直播的角色
function M:RefreshCurLivingRole()

    local uiElemsBinder = self.uiElemsBinder
    local key_main = string.format("STAR_LIVE_TITLE_%s",self.cur_live_role_id)
    local key_sub = string.format("STAR_LIVE_SUB_%s",self.cur_live_role_id)
    local role_id = self.cur_live_role_id 


    --如果还在弹送礼物
    if self.bubbleShowTimer ~= nil then
        self.bubbleShowTimer:Stop()
        self.bubbleShowTimer = nil
        self.sendGiftBubbleIndex = nil
        self.sendGiftList = nil
    end

    self.summerLiveModel:SetLastLiveId(role_id)
    --
    uiElemsBinder.roleName.text = i18NStr[key_main]
    uiElemsBinder.roleDesc.text = i18NStr[key_sub]

    local live_info = role_infos[role_id]

    uiElemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(role_id, live_info.skinId,nil, self.uiResLoaderCmptCache)
    
    local res_name = role_id

    if role_infos[role_id].skinId ~= 0 then
        res_name = role_infos[role_id].skinId
    end

    local role_prfab = self.prefabLoader:Load(EResType.Spine, res_name)

    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    if role_id == 10014 then
        uiElemsBinder.roleEvent:GetComponent("RectTransform").anchoredPosition = Vector3.New(150,-218,0)
    else
        uiElemsBinder.roleEvent:GetComponent("RectTransform").anchoredPosition = Vector3.New(8.7,-218,0)
    end
    uiElemsBinder.roleRtf.anchoredPosition = Vector3.New(role_offset_cfg[role_id].x,role_offset_cfg[role_id].y,0)
    self.roleGo = FunctionUtil.newObject(role_prfab, uiElemsBinder.roleRtf.transform)
    ---        
    self:RefreshLiveDataShow()
    self:ShowWelcome()
end

--切换角色改变弹幕
function M:RefreshBarrage()
  local uiElemsBinder = self.uiElemsBinder
  for k,v in pairs(self.barrage_list or {}) do
      for idx,item in pairs(v or {}) do
        if item then
            item:Destory()
        end
      end
  end
  self.barrage_list = nil
  self.barrage_list = {
      [1] = {},
      [2] = {},
      [3] = {},
      [4] = {},
      [5] = {},
      [6] = {},
      [7] = {},
      [8] = {}
  }

  if uiElemsBinder.barrageContentRtf.gameObject.activeSelf then
    self:CreateBarrage()
  end
end

--刷新结束时间
function M:RefreshLiveEndTime()
    local uiElemsBinder = self.uiElemsBinder
    local is_exchange_time = self.curTime >= self.activity_data.endTime
    local content = "" 
    if is_exchange_time then
        local timestr = get_time_desc(self.activity_data.receiveEndTime)
        content = string.format("%s%s",i18NStr.STAR_LIVE_EX_TIME,timestr)
    else
        local timestr = get_time_desc(self.activity_data.endTime)
        content = string.format("%s%s",i18NStr.STAR_LIVE_END_TIME,timestr)
    end
    uiElemsBinder.liveEndTimeTxt.text = content
end
--刷新人气热度排行显示(No.，人气，热度)，是否关注状态
function M:RefreshLiveDataShow()
    local live_data = self.summerLiveModel:GetSummerLiveData(self.cur_live_role_id)
    log("the live_data is %s",TableUtil.ToString(live_data))

    if live_data then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.rankTxt.text = string.format("No.%s",live_data.rank)
        uiElemsBinder.watchTxt.text = live_data.awardNum
        uiElemsBinder.hotTxt.text = live_data.focusNum
        local is_follow = live_data.isFocus
        if is_follow then
            uiElemsBinder.focusBtn:SetActive(false)
            uiElemsBinder.focusedBtn:SetActive(true)
        else
            uiElemsBinder.focusBtn:SetActive(true)
            uiElemsBinder.focusedBtn:SetActive(false)
        end
        --代币数量
        uiElemsBinder.currecyNum.text = live_data.coinNum
    end
end

function M:OnClickRoleEvent()
    local uiElemsBinder = self.uiElemsBinder
    if self.sendGiftBubbleIndex == nil then
        LuaUtil.UpdateRandomSeed()
        local random_index = math.random(1,4)
        local str_key = string.format("STAR_BUBBLE_%s_%s",self.cur_live_role_id,random_index)
        local content = string.format(i18NStr[str_key],self.my_user_name)

        uiElemsBinder.bubble:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(self.roleGo)
        if ele then
            if  self.cur_live_role_id == 10013 then
                if random_index == 1 then
                    ele.skeleton.Skeleton:SetSkin("weixiao")

                elseif random_index == 2 then
                    ele.skeleton.Skeleton:SetSkin("haixiu")

                elseif random_index == 3 then
                    ele.skeleton.Skeleton:SetSkin("xingfeng")
                elseif random_index == 4 then
                    ele.skeleton.Skeleton:SetSkin("weixiao")
                end
            elseif self.cur_live_role_id == 10014 then
                if random_index == 1 then
                    ele.skeleton.Skeleton:SetSkin("weixiao")
                elseif random_index == 2 then
                    ele.skeleton.Skeleton:SetSkin("haixiu")
                elseif random_index == 3 then
                    ele.skeleton.Skeleton:SetSkin("xingfen")
                elseif random_index == 4 then
                    ele.skeleton.Skeleton:SetSkin("weixiao")
                end
    
            elseif self.cur_live_role_id == 10015 then
                if random_index == 1 then
                    ele.skeleton.Skeleton:SetSkin("weixiao")
                elseif random_index == 2 then
                    ele.skeleton.Skeleton:SetSkin("jingya")
                elseif random_index == 3 then
                    ele.skeleton.Skeleton:SetSkin("weixiao")
                elseif random_index == 4 then
                    ele.skeleton.Skeleton:SetSkin("xingfeng")
                end
            elseif self.cur_live_role_id == 10009 then
                if random_index == 1 then
                    ele.skeleton.Skeleton:SetSkin("weixiao")
                elseif random_index == 2 then
                    ele.skeleton.Skeleton:SetSkin("weixiao")
                elseif random_index == 3 then
                    ele.skeleton.Skeleton:SetSkin("haixiu")
                elseif random_index == 4 then
                    ele.skeleton.Skeleton:SetSkin("xingfen")
                end
            end
            ele.skeleton.Skeleton:SetSlotsToSetupPose()
        end

        uiElemsBinder.bubbleContent.text = content
        if self.bubbleShowTimer ~= nil then
            self.bubbleShowTimer:Stop()
            self.bubbleShowTimer = nil
        end
        self.bubbleShowTimer = self.timerTable:Append(function()
            uiElemsBinder.bubble:SetActive(false)
            ele.skeleton.Skeleton:SetSkin("Normal")
            ele.skeleton.Skeleton:SetSlotsToSetupPose()
        end,5.8,1)
    end
end

--打赏信息统计
function M:OnClickTotal()
    UIHelper.ShowView(UIViewDef.SummerLiveDataDesc,self.activity_id)
end

----------------------------------NET_EVENT----------------------
function M:liveGiveGift(data,req_data)

    local giftId = req_data.giftId
    local liveId = req_data.liveId
    local num = req_data.num
    --赠送礼物动画
    local uiElemsBinder = self.uiElemsBinder
    local go_temp = uiElemsBinder.gift_bubble_list[giftId]
    local love_temp = uiElemsBinder.loveGo
    local gift_go = FunctionUtil.newObject(go_temp,uiElemsBinder.giftAimContent.transform)
    gift_go:SetActive(true)
    local pos = uiElemsBinder.roleEvent.transform.position
    local origin_pos = uiElemsBinder.gift_list[giftId].transform.position
    local ele = CommonHelper.GetUIElemBinder(gift_go)
    ele.count.text = "X"..num
    gift_go.transform.position = origin_pos
    
    local send_a_gift = function()
        local item = { liveId = liveId,giftId = giftId,num = num}
        if self.sendGiftList == nil then
            self.sendGiftList = {}
        end
        table.insert(self.sendGiftList,item)
        if self.sendGiftBubbleIndex == nil then
            self.sendGiftBubbleIndex = 1
            self:ShowSendGiftBubble()
        end
        --请求数据
        local lang = LocalizationUtil.GetLanguageCode()
        self.summerLiveModel:liveDetail(self.activity_id,self.cur_live_role_id,lang,false)
        self.summerLiveModel:liveRedPoint(self.activity_id)
    end

    gift_go.transform:DOMove(pos,0.5):OnComplete(function()
        gift_go:SetActive(false)
        local love_go = FunctionUtil.newObject(love_temp,uiElemsBinder.giftAimContent.transform)
        love_go.transform.position = pos
        love_go:SetActive(true)
        csharp.GameObject.Destroy(gift_go,1)
        love_go.transform:DOMove(pos,1.8):OnComplete(function()
            send_a_gift()
            csharp.GameObject.Destroy(love_go,1)
        end)
    end)
end

function M:ShowSendGiftBubble()
  
    local item = self.sendGiftList[self.sendGiftBubbleIndex]
    if item then
        self:StopResetTimer()
        if self.cur_live_role_id == item.liveId then
            local uiElemsBinder = self.uiElemsBinder
            local tip_idx = item.giftId
            if item.num >= 3 and item.giftId == 4 then
                tip_idx = 5
            end
            local str_key = string.format("STAR_GIFT_%s_%s",self.cur_live_role_id,tip_idx)
            local content = string.format(i18NStr[str_key],self.my_user_name)
            uiElemsBinder.bubble:SetActive(true)
            uiElemsBinder.bubbleContent.text = content
            local ele = CommonHelper.GetUIElemBinder(self.roleGo)
            if ele then
                --飞鸟
                if item.liveId == 10013 then
                    if tip_idx ==  1 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx == 2 then
                        ele.skeleton.Skeleton:SetSkin("xingfeng")
                    elseif tip_idx == 3 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx ==  4 then
                        ele.skeleton.Skeleton:SetSkin("xingfeng")
                    elseif tip_idx == 5 then
                        ele.skeleton.Skeleton:SetSkin("xingfeng")
                    end
                    
                elseif item.liveId == 10014 then
                    
                    if tip_idx ==  1 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx == 2 then
                        ele.skeleton.Skeleton:SetSkin("xingfen")
                    elseif tip_idx == 3 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx ==  4 then
                        ele.skeleton.Skeleton:SetSkin("xingfen")
                    elseif tip_idx == 5 then
                        ele.skeleton.Skeleton:SetSkin("xingfen")
                    end

                elseif  item.liveId == 10015 then

                    if tip_idx ==  1 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx == 2 then
                        ele.skeleton.Skeleton:SetSkin("xingfeng")
                    elseif tip_idx == 3 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx ==  4 then
                        ele.skeleton.Skeleton:SetSkin("jingya")
                    elseif tip_idx == 5 then
                        ele.skeleton.Skeleton:SetSkin("jingya")
                    end

                elseif item.liveId == 10009 then

                    if tip_idx == 1 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx == 2 then
                        ele.skeleton.Skeleton:SetSkin("haixiu")
                    elseif tip_idx == 3 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx ==  4 then
                        ele.skeleton.Skeleton:SetSkin("xingfen")
                    elseif tip_idx == 5 then
                        ele.skeleton.Skeleton:SetSkin("xingfen")
                    end

                end
                ele.skeleton.Skeleton:SetSlotsToSetupPose()
            end

            --there....
           
            SoundManager.PlayWithPathByRole("summerLive","thank_"..item.liveId,SoundType.RoleAct,item.liveId)
            
            self.bubbleShowTimer = self.timerTable:Append(function()

                if item.liveId == 10013 then
                    if tip_idx == 4 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx == 5 then
                        ele.skeleton.Skeleton:SetSkin("xingfeng")
                    else
                        ele.skeleton.Skeleton:SetSkin("Normal")
                    end

                elseif item.liveId == 10014 then
                    if tip_idx == 4 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx == 5 then
                        ele.skeleton.Skeleton:SetSkin("xingfen")
                    else
                        ele.skeleton.Skeleton:SetSkin("Normal")
                    end

                elseif item.liveId == 10015 then
               
                    if tip_idx == 4 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx == 5 then
                        ele.skeleton.Skeleton:SetSkin("xingfeng")
                    else
                        ele.skeleton.Skeleton:SetSkin("Normal")
                    end

                elseif item.liveId == 10009 then
                    if tip_idx == 4 then
                        ele.skeleton.Skeleton:SetSkin("weixiao")
                    elseif tip_idx == 5 then
                        ele.skeleton.Skeleton:SetSkin("haixiu")
                    else
                        ele.skeleton.Skeleton:SetSkin("Normal")
                    end
                end

                ele.skeleton.Skeleton:SetSlotsToSetupPose()
                if self.sendGiftBubbleIndex + 1 <= #self.sendGiftList then
                    self.sendGiftBubbleIndex = self.sendGiftBubbleIndex + 1
                    self:ShowSendGiftBubble()
                else
                    self.sendGiftBubbleIndex = nil
                    self.sendGiftList = nil
                    uiElemsBinder.bubble:SetActive(false)
                    if tip_idx == 5 or tip_idx == 4 then
                        self.resetTimer = self.countDownTable:Append(function()
                            ele.skeleton.Skeleton:SetSkin("Normal")
                            ele.skeleton.Skeleton:SetSlotsToSetupPose()
                        end,3.2,1)
                    end
                end
            end,5.8,1)
        end
    end
end

function M:focusLive(data,req_data)
    --关注成功
    local uiElemsBinder = self.uiElemsBinder
    local liveId = req_data.liveId
    if liveId == self.cur_live_role_id then
        uiElemsBinder.focusBtn:SetActive(false)
        uiElemsBinder.focusedBtn:SetActive(true)
    end
    local lang = LocalizationUtil.GetLanguageCode()
    self.summerLiveModel:liveDetail(self.activity_id,self.cur_live_role_id,lang,false)
end

function M:cancelFocus(data,req_data)

    --取消关注成功
    local uiElemsBinder = self.uiElemsBinder
    local liveId = req_data.liveId
    if liveId == self.cur_live_role_id then
        uiElemsBinder.focusBtn:SetActive(true)
        uiElemsBinder.focusedBtn:SetActive(false)
    end
    local lang = LocalizationUtil.GetLanguageCode()
    self.summerLiveModel:liveDetail(self.activity_id,self.cur_live_role_id,lang,false)
end

function M:pushChatting(data,req_data)
    --发送弹幕
    local liveId = req_data.liveId
    ---是这个主播且开了弹幕模式
    local live_data = self.summerLiveModel:GetSummerLiveData(self.cur_live_role_id)
    local is_open_barrage_mode = self:IsBarrageMode()
    if liveId == self.cur_live_role_id and is_open_barrage_mode then
        -- 弹幕实体数量是否达到预定？
        local num = self:get_playing_barrage_count()
        if num == 0 then
            self:CreateBarrage()
        elseif num < 20 then
            self:CreateBarrage(num + 1)
        end
        self.barrageContents = live_data.chatwords
        local len = #self.barrageContents
        --切换位置--让自己发的弹幕趁早出现
        local the_end_idx = self:get_next_barrage_content_idx() --最后运行中出现的弹幕index
        local tran_idx = math.min(the_end_idx + 1,len)
        local temp = self.barrageContents[tran_idx]
        local endItem = self.barrageContents[len]
        self.barrageContents[tran_idx] = endItem
        self.barrageContents[len] = temp
    end
end


function M:liveDetail(data,req_data)
    if req_data.liveId == self.cur_live_role_id then
        self:RefreshLiveDataShow()
        if req_data.includeChatWords then
            self:RefreshBarrage()
        end
    end
end

--粉丝个人榜
function M:userLiveRank(data,req_data)
   
    local fan_rank_data = self.summerLiveModel:GetFanRankData()
    if fan_rank_data then
        local rank_list = {}
        local ranks = fan_rank_data.rankList or {}
        for i = 1,100 do
            local item = {point = 0,skinId = 0,rank =i,profileFrameId =0,nickname = "",id  = 0, roleId = 0, is_temp = true }
            table.insert(rank_list,item)
        end
        for index,item in ipairs(ranks or {}) do
            rank_list[index] = item
        end
        self.fan_list:UpdateListData(rank_list)
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.myNo3:SetActive(false)
        uiElemsBinder.myNo2:SetActive(false)
        uiElemsBinder.myNo1:SetActive(false)
        uiElemsBinder.myRankState.text = ""
        if fan_rank_data.selfPoint <= 0 then
            uiElemsBinder.myRankState.text = i18NStr.STAR_LIVE_NOT_JOIN
        else
            if fan_rank_data.selfRank == 1 then
                uiElemsBinder.myNo1:SetActive(true)
            elseif fan_rank_data.selfRank == 2 then
                uiElemsBinder.myNo2:SetActive(true)
            elseif fan_rank_data.selfRank == 3 then
                uiElemsBinder.myNo3:SetActive(true)
            else
                if fan_rank_data.selfRank > 100 then

                    if math.floor((fan_rank_data.selfRank / fan_rank_data.total)  * 100) <= 0 then
                        uiElemsBinder.myRankState.text = "1%"
                    else
                        uiElemsBinder.myRankState.text = string.format(i18NStr.STAR_LIVE_RANK_FORMAT_2 ,math.floor((fan_rank_data.selfRank / fan_rank_data.total)  * 100).."%" )
                    end
                else
                    uiElemsBinder.myRankState.text = tostring(fan_rank_data.selfRank)
                end
            end
        end

        uiElemsBinder.myScore.text = tostring(fan_rank_data.selfPoint)
        local user_base_data = self.playerModel:GetHomeUserBaseData(4)
        uiElemsBinder.myName.text = user_base_data.nickname
        local skin_id = self.playerModel:GetHallSkinID()
        local role_id = self.playerModel:GetHallRoleID()
        uiElemsBinder.myRoleImg.sprite = UIHelper.LoadHeadSimple(role_id, skin_id,0, self.uiResLoaderCmptCache)
    end
end

function M:rankAward(data,req_data)
  
    local rank_reward = self.summerLiveModel:GetRankReward()
    if rank_reward then
        self.reward_list:UpdateListData(rank_reward)
    end
end

--主播总榜
function M:liveRank(data,req_data)

    local live_rank_data = self.summerLiveModel:GetLiveRankData()
    table.sort(live_rank_data.ranks,function(a,b)
        local rank_a = a.rank
        local rank_b = b.rank
        return rank_a < rank_b
    end)
    if live_rank_data then
        self.anchor_list:UpdateListData(live_rank_data.ranks)
    end
end

function M:OnActivityList(data,req_data)

    local aim_act = self.activityModel:GetAimActivity(self.activity_id)
    if aim_act then
        self:CleanAddTimer()
        self.curTime = aim_act.currentTime
        self.addTimer = self.countDownTable:Append(function()
            self.curTime = self.curTime + 1
            if self.curTime >= self.activity_data.endTime and self.refresh_ex_show == false then
                self.refresh_ex_show = true
                --切换到兑换时间显示
                self:RefreshLiveEndTime()
            end
            if self.curTime >= self.activity_data.receiveEndTime and self.is_activity_end == false  then
                self.is_activity_end = true
                self:CleanAddTimer()
                CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
                self:Close()
            end
        end,1,-1)     
    else
        self.is_activity_end = true
    end
end

function M:liveRedPoint(data,req_data)

    local red_data = data
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taskRedPoint:SetActive(red_data.taskRed)
    uiElemsBinder.rewardRedPoint:SetActive(red_data.liveRed)
    uiElemsBinder.dessertRedPoint:SetActive(red_data.gameRed)
end

function M:OnSummerLiveGameExit()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.mainContent:SetActive(false)
    uiElemsBinder.mainContent:SetActive(true)
end

--更新多语言
function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    --top_bar 粉丝榜
    uiElemsBinder.topRank.text = i18NStr.STAR_LIVE_RANK
    uiElemsBinder.topLeader.text = i18NStr.STAR_LIVE_LEADER
    uiElemsBinder.topScore.text = i18NStr.STAR_LIVE_SCORE

    --top_bar 主播榜
    uiElemsBinder.topRank2.text = i18NStr.STAR_LIVE_RANK
    uiElemsBinder.topAnchor.text = i18NStr.STAR_LIVE_ROLE
    uiElemsBinder.topRewardScore.text = i18NStr.STAR_LIVE_SCORE
    uiElemsBinder.totalTxt.text = i18NStr.STAR_DATA_STA

    self.rank_tabs:UpdateName({ i18NStr.STAR_LIVE_TAB_1,i18NStr.STAR_LIVE_TAB_2,i18NStr.STAR_LIVE_TAB_3})

     --top_bar 排行奖励
    uiElemsBinder.topRank3.text = i18NStr.STAR_LIVE_RANK
    uiElemsBinder.topRewardScore2.text = i18NStr.STAR_LIVE_REWARD
    uiElemsBinder.rewardDesc.text = i18NStr.STAR_LIVE_RE_TIP

    local lang_type = LocalizationUtil.GetLanguage()
    if lang_type == LanguageType.English then
        uiElemsBinder.sendGiftDescTxt.fontSize = 16
    end
    uiElemsBinder.sendGiftDescTxt.text = i18NStr.STAR_GIFT_GET_WAY

    uiElemsBinder.focusTxt.text = i18NStr.STAR_FOLLOW
    uiElemsBinder.unFocusTxt.text = i18NStr.STAR_FOLLOW_DONE

    uiElemsBinder.placeholder.text = i18NStr.STAR_BR_INPUT

    uiElemsBinder.descRuleTxt.text = i18NStr.STAR_RULE_DESC_TIP

    uiElemsBinder.liveTitle.text = i18NStr.STAR_ACT_THE_TITLE
    uiElemsBinder.previewTxt.text = i18NStr.STAR_REC_REVIEW
    
    if lang_type == LanguageType.English then
        uiElemsBinder.rewardRtf.anchoredPosition = cache_vec3:Set(-23,-11,0)
    else
        uiElemsBinder.rewardRtf.anchoredPosition = cache_vec3:Set(-27,-11,0)
    end

end

return M
