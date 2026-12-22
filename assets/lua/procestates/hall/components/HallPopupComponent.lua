--[[
    大厅 依次弹框组件
    并处理一些网络请求
]]
local M = class()
local TimerTable = require "Common/TimerTable"

local task_mutex_view_def = {
   -- [UIViewDef.Tournament] = true,
    [UIViewDef.Matching] = true,
    [UIViewDef.Log] = true,
    [UIViewDef.Watch] = true,
    [UIViewDef.TournamentBuild] = true,
    [UIViewDef.FriendRoomMain] = true,
    [UIViewDef.FriendRoomReady] = true,
    [UIViewDef.TournamentChampion] = true,
    [UIViewDef.TournamentResult] = true,
    [UIViewDef.Draw] = true,
    [UIViewDef.Friend] = true,
    [UIViewDef.TournamentBuildHall] = true,
    [UIViewDef.TournamentOffice] = true,
    [UIViewDef.OfficeMatching] = true,
    [UIViewDef.OfficeMatching3P] = true,
}

local EPopUpType = {
    Notice = UIViewDef.Notice.viewName, --Notice
    Task = UIViewDef.Task.viewName,
    Activity = UIViewDef.Activity.viewName, --活动外框的
    ActivityPlayGame = UIViewDef.ActivityPlayGame.viewName, --玩牌活动
    SpecialPack =  UIViewDef.SpecialPack.viewName,--特别推荐
    MahjongStrongest =  UIViewDef.MahjongStrongest.viewName,--麻雀最强战
    SpecialPackNewGiftPop =  UIViewDef.SpecialPackNewGiftPop.viewName,--新手礼包强弹
    ActivityNormalSign =  UIViewDef.ActivityNormalSign.viewName,--常驻签到
    AiChallengePop=UIViewDef.ActivityAIChallengePop.viewName,--Ai挑战塞
    SignPop = UIViewDef.SignPop.viewName,
}

function M:Init(owner)
    self.componentOwner = owner
    self.timerTable = TimerTable.new()
    local taskModel = GameModules.ModelMgr:GetModel(EModelType.Task)
    self.taskModel = taskModel
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.hallPopModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
    self.settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    ---@type AILogModel
    self.aiLogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.clubModel = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.anotherWorldStampModel = GameModules.ModelMgr:GetModel(EModelType.AnotherWorldStampModel)
    self.pop_customer_win = false
    self.is_get_red_msg = false
    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.init_pop = false
    self.push_ad_test = false
    self.get_message_num = 0
    self.total_message_num = 4
end

function M:OnLevelLoaded(is_from_login, show_view_def)

    self.is_from_login = is_from_login
    self.show_view_def = show_view_def
    local taskModel = self.taskModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.get_message_num = 0
    self.total_message_num = 4
    self.is_waiting_popup = false
    self.re_waiting_popup = false

    self.is_get_task_data = false
    GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):userMessage()
    if is_from_login then
        self.is_waiting_popup = true
        --特殊礼包
        activityModel:specialBag(is_from_login)
        activityModel:activityList()
        activityModel:popWindows()
        taskModel:userTask()
        self.redDotModel:userRedDot()
        self.shopModel:storeRed()
        self.settingModel:userSetting()
        self.achievementModel:TryPopAchNotice()
        self.aiLogModel:studyHeartConfig()
        self.playerModel:getTitleList()
        self.mahjongStudyModel:mjPracticeHome()
        self.clubModel:clubEntryInfo()
    else
        activityModel:specialBag()
        self.re_waiting_popup = true
        taskModel:userTask()
        ---再一次请求数据----
        self:ChenAiChallengePopByStage()
        activityModel:activityList()
        self.shopModel:storeRed()
        self.achievementModel:TryPopAchNotice()
        self.clubModel:clubEntryInfo()
    end
    --是否有抽卡缓存，没有则请求一次,防止进入闪烁
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local pool_data = shopModel:GetPoolList()
    if pool_data == nil then
        shopModel:getDraw()
    end
    self.is_req_unfinish_room = false

end

function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.userMessage, self.OnUserMessage)
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.userTask, self.OnUserTask)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnSpecialBag)
    Event.AddSelfListener(self, NetEvt.cmd_user_task_finish, self.OnUserTaskFinish)
    Event.AddSelfListener(self, InternalEvt.on_view_close, self.OnViewClose)
    Event.AddSelfListener(self, InternalEvt.on_activity_tab_change, self.OnActivityTabChange)
    Event.AddSelfListener(self, NetEvt.arenaRoomUnfinishedInfo, self.OnArenaRoomUnfinishedInfo)
    Event.AddSelfListener(self, NetEvt.xmasUnfinishedInfo, self.OnxmasUnfinishedInfo)
    Event.AddSelfListener(self, NetEvt.getNewYear, self.OnGetNewYear)
    Event.AddSelfListener(self, NetEvt.getAnniversary, self.OnGetAnniversary)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot,self.OnCmdUserRedDot)
    Event.AddSelfListener(self, NetEvt.getRoleInfo,self.OnGetRoleInfo)

    Event.AddSelfListener(self, InternalEvt.on_hall_return_pop, self.OnReturnMainPop)

end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    self.popup_actions = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:CheckIsHavePop(item,popType)
    --检查签到等可能存在重复的弹窗，是否有对应弹窗， 不用重复弹出
    if item.info and item.info.pop_type == popType and self.popup_actions then
        if #self.popup_actions > 0 then
            for i = #self.popup_actions, 1, -1 do
                local action_info = self.popup_actions[i]
                if action_info.info ~= nil and action_info.info.pop_type == popType then
                    return true
                end
            end
        end
    end
    return false
end


function M:AddPopupAction(item)
    self.popup_actions = self.popup_actions or {}

    --有签到了不重复弹
    if self:CheckIsHavePop(item,EPopUpType.SignPop) then
        return
    end

    if #self.popup_actions <= 0 then
        item.isDelay = true
    end
    table.insert(self.popup_actions, item)
    self.hallPopModel:SetPopActions(self.popup_actions)
end

function M:DoPopupActions(isImmediate)
    if self.popup_actions == nil then
        return
    end
    if #self.popup_actions <= 0 then
        self.popup_actions = nil
        Event.Brocast(InternalEvt.popup_finish)
        return
    end

    local action_info = self.popup_actions[1]
    --如果要延迟，延迟0.8秒后弹出
    if action_info and action_info.isDelay and not isImmediate then
        GameModules.UIMgr:ShowMask(true) --禁止点击
        self.timerTable:Clear()
        self.timerTable:Append(function()
            GameModules.UIMgr:ShowMask(false)
            table.remove(self.popup_actions, 1)
            if action_info then
                action_info.action()
            end
        end,0.8,1)
    else
        table.remove(self.popup_actions, 1)
        if action_info then
            action_info.action()
        end
    end
end

function M:InitPopupWindows()
    if not self.is_from_login then
        return
    end
    --大会战进行中
    if UIHelper.IsViewShow(UIViewDef.OfficeMatching3P) or UIHelper.IsViewShow(UIViewDef.OfficeMatching) then
        return
    end
    self.is_waiting_popup = false
    --先判断公告弹框
    --优先级 公告弹框， 活动弹框, 任务弹框
    self.popup_actions = {}
    --[[local activity_list_data = self.activityModel:GetActivityList()
    --                                              (跳出) ->(关闭公告)$home进入活动banner
    --新弹框顺序                                       |                     ||
    --其他签到判定 -> 每日签到 ->登录次数判定->(凌晨5点后)->公告->活动banner----> 活动无跳出(∞) 
    --                                 ->(非凌晨5点后)->更新公告
    --                                                     |
    --                                                    (跳出)->(关闭公告)$home 进入新活动banner判定（∞）
    --新弹框流程
    --其他签到活动
    local is_has_other_check = false --是否还有其他签到
    if is_has_other_check then
        --do something 
        local item = {}
        item.action = function()
            --UIHelper.ShowView(UIViewDef.?)
        end
        item.info = {}  
    end]]

    local is_first_times_login = false 
    local now = os.time()
    local cur_time = os.date("%Y/%m/%d", now)
    local save_time = csharp.PlayerPrefs.GetString(PrefsKey.pop_first_login_day,"0")
    local hour_m_5 = tonumber(os.date("%H", now))
    if save_time ~= cur_time and hour_m_5 >= 5 then
       --不是同一天，算新一天的登录登录
       is_first_times_login = true
       csharp.PlayerPrefs.SetString(PrefsKey.pop_first_login_day,cur_time)
    end
    

    --回归系统
    self:CheckBackPop()

    --DR Sign
    self:CheckDRSign(is_first_times_login)
    -- PP Sign
    self:CheckPPSign(is_first_times_login)

    --LR sign
   -- self:CheckLRSign(is_first_times_login)

    --KJ Sign
    self:CheckKJSign(is_first_times_login)
    
    --元旦签到：如果没有签到，自动弹框 add by Jack
    self:CheckYuanDanPop()

    --联动签到：每日没弹过则强弹
    self:CheckLinkagePop(is_first_times_login)

    --特别签到
    self:CheckSpecialSignPop()

    --检测每日签到
    self:CheckDaySign()
    ----空蝉月海签到
    self:CheckNewbieRoleGiveAwaySign();

    --OV联动奖励 策划额外移出来！！
    self:CheckOVLoginAward(is_first_times_login)

    --璀璨天梯每日第一名弹窗
    self:CheckResplendentLadderTop1DailyPopup()

    self:TryPopTwitterBindMail()

    --邮箱绑定弹出--灰度测试
    self:CheckMailBindTest()

    --公告弹出判断
    self:CheckPublicPop()

    --特殊的礼包
    self:CheckSpecialPackPop()

    --额外新手礼包弹出逻辑  新手引导中不弹，老用户不弹，弹过一次了的不弹
    self:CheckNewUserSpecialPackPop()
    --一些新活动的banner (独立的)
    --新手礼包强弹 此版本注释 25.7.10
    --self:CheckNewUserGiftPop()
    --SP升级礼包强弹
    self:CheckSpUpgradeGiftPop()

    --ai突围活动弹窗
    self:ChenAiChallengePop()

    --在线客服
    self:CheckCustomerPop()

    --血流玩法pop
    self:CheckBleedPop()

    self:DoPopupActions()

    --AdTest
    self:CheckAbTestPop()
    --
    -- self:DoPopupTwSelect()

    self:CheckEmialLoginPop()

    self.init_pop = true
end


function M:TryPopTwitterBindMail()
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    local login_data = loginModel:GetLoginData()
    local pop = login_data.twitterEmailGuide
    if pop then
        UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.account_security_remind_twitter_login_desc, function()
            UIHelper.ShowView(UIViewDef.EmailBind)
        end,nil,nil,i18NStr.account_security_remind_twitter_login_btn,nil,false,true,i18NStr.account_security_remind_twitter_login_title,nil,false,false)
    end
end

function M:CheckAbTestPop()

    if self.push_ad_test == false then
        local state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.AbtestGuidePoint)
        if state then
            local item = {}
            item.action=function()
                local state2 = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.AbtestGuidePoint)
                if state2 then
                    self.guideModel:StartSpecialGuide(4004)
                    self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.AbtestGuidePoint,false)
                    self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.AbtestGuidePoint})   
                end
            end
            item.info = {}
            self:AddPopupAction(item)
            self.push_ad_test = true
            return true
        end
    end
end

function M:DoPopupTwSelect()
    --是否弹出台麻段位战选项
    local cur_lan = LocalizationUtil.GetLanguage()
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local taiwanStageSelect = sdkModel:GetIsTaiwanStageSelect()
    if taiwanStageSelect and cur_lan == LanguageType.ChineseTraditional then
        local item = {}
        item.action=function()
            UIHelper.ShowView(UIViewDef.TaiWanMatchSelect)
        end
        item.info = {}
        self:AddPopupAction(item)
    end    
end

function M:CheckLRSign(is_first_times_login)
    local dalAct = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.LySign)
    if dalAct and is_first_times_login and dalAct.redPoint then
        local item = {}
        item.action = function()   
            UIHelper.ShowView(UIViewDef.ActivityLRSign,dalAct)
        end       
        item.info = {}   
        self:AddPopupAction(item)
    end
end

function M:CheckKJSign(is_first_times_login)
    local dalAct = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.KJSignAct)
    if dalAct and is_first_times_login and dalAct.redPoint then
        local item = {}
        item.action = function()   
            UIHelper.ShowView(UIViewDef.ActivityKJSign,dalAct)
        end       
        item.info = {}   
        self:AddPopupAction(item)
    end
end


function M:CheckDRSign(is_first_times_login)
    local drAct = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.DRSignNew)
    if drAct and is_first_times_login then
        local item = {}
        item.action = function()   
            UIHelper.ShowView(UIViewDef.DRLinkageSign,drAct)
        end       
        item.info = {}   
        self:AddPopupAction(item)
    end
end

function M:CheckPPSign(is_first_times_login)
    local dalAct = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.PPSign)
    if dalAct and is_first_times_login and dalAct.redPoint then
        local item = {}
        item.action = function()   
            UIHelper.ShowView(UIViewDef.ActivityPPSign,dalAct)
        end       
        item.info = {}   
        self:AddPopupAction(item)
    end
end

--空蝉月海签到
function M:CheckNewbieRoleGiveAwaySign()
    local roleAct = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.NewbieRoleGiveAwaySign)
    if roleAct ~= nil and roleAct.pop then
        local item = {}
        item.action = function()
            UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwaySign)
        end
        item.info = {}
        self:AddPopupAction(item)
    end
end

--检测回归弹窗
function M:CheckBackPop()
    --回归系统
    local comebackAct = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.ComeBack)
    if comebackAct then
        local returnActivity = comebackAct.returnActivity
        if returnActivity then
            local data = returnActivity[1]
            if data and not data.finishStory then
                local item = {}
                item.action = function()
                    CommonHelper.GameFlowLog("back_activation")
                    local story_cfg = Configuration.GetStoryConfig("story_900001")
                    if story_cfg then
                        UIHelper.ShowView(UIViewDef.StoryInterpretation,story_cfg,function ()
                            UIHelper.ShowView(UIViewDef.ComeBackCard)
                            
                            local comeBackModel = GameModules.ModelMgr:GetModel(EModelType.ComeBackModel)
                            comeBackModel:finishStoreStory()
                        end,true)
                    end
                end
                item.info = {}
                self:AddPopupAction(item)
                local comeBackModel =  GameModules.ModelMgr:GetModel(EModelType.ComeBackModel)
                if not comeBackModel:GetPlayMainAimState() then
                    comeBackModel:ReSetPlayAimState()
                end
            end
        end
    end
end

--元旦签到：如果没有签到，自动弹框 add by Jack
function M:CheckYuanDanPop()
    local newYearData = self.activityModel:GetNewYearData()
    if newYearData ~= nil and newYearData.signStatus == 1 then
        local item = {}
        item.action = function()
            UIHelper.ShowView(UIViewDef.ActivityNewYear, self.activityModel:GetActivityData(EnumDefine.ActivityType.NewYear))
        end
        item.info = {}
        self:AddPopupAction(item)
    end
end

--联动签到：每日没弹过则强弹  包括联动结束，联动预热，联动签到等
function M:CheckLinkagePop(is_first_times_login)
--[[    local ovSignActivityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.OvSign)
    if ovSignActivityData then
        if is_first_times_login then
            local item = {}
            item.action = function()
                UIHelper.ShowView(UIViewDef.OVLinkageSign, ovSignActivityData)
            end
            item.info = {}
            self:AddPopupAction(item)
        end
    end

    local ovSignEndvalue = csharp.CryptoPrefs.GetInt("OvSignEndPop", 0)
    if ovSignEndvalue == 0 then
        local ovSignEndActivityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.OvSignEnd)
        if ovSignEndActivityData then
            local item = {}
            item.action = function()
                UIHelper.ShowView(UIViewDef.OVLinkageEnd, ovSignEndActivityData)
            end
            item.info = {}
            self:AddPopupAction(item)
        end
    end]]

    local ghSignActivityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.GHSign)
    if ghSignActivityData then
        if is_first_times_login then
            local item = {}
            item.action = function()
                UIHelper.ShowView(UIViewDef.GHLinkageSign, ghSignActivityData)
            end
            item.info = {}
            self:AddPopupAction(item)
        end
    end

    local ghSignEndvalue = csharp.CryptoPrefs.GetInt("GHSignEndPop", 0)
    if ghSignEndvalue == 0 then
        local ghSignEndActivityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.GHSignEnd)
        if ghSignEndActivityData then
            local item = {}
            item.action = function()
                UIHelper.ShowView(UIViewDef.GHLinkageEnd, ghSignEndActivityData)
            end
            item.info = {}
            self:AddPopupAction(item)
        end
    end

    local kdSignActivityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.KDSign)
    if kdSignActivityData then
        if is_first_times_login then
            local item = {}
            item.action = function()
                UIHelper.ShowView(UIViewDef.KDLinkageSign, kdSignActivityData)
            end
            item.info = {}
            self:AddPopupAction(item)
        end
    end
end

--邮箱绑定弹出--灰度测试
function M:CheckMailBindTest()
    if self.activityModel:IsHiddenForCurrentChannel(EnumDefine.ActivityType.BindMail) then
        return
    end
    local user_data = self.playerModel:GetUserData()
    local bind_mail_notice_state = self.hallPopModel:GetBindMailNoticeState()
    local cur_time = CommonHelper.GetCurrSrvTime()
    local last_time = 1788825540 --<-写死的时间
    local bind_act = self.activityModel:GetActivityData(EnumDefine.ActivityType.BindMail)
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    local isGuestLogin = loginModel:IsGuestLogin()
    local is_android =  csharp.Application.platform == csharp.RuntimePlatform.Android
    if user_data.email == "" and bind_mail_notice_state and cur_time <= last_time and bind_act and isGuestLogin and is_android  then
        local item = {}
        item.action = function()
            local content = i18NStr.account_security_reminder_text
            local title = i18NStr.account_security_reminder_title
            local ok_txt = i18NStr.BIND_NOW
            local toggleParams = {
                name = i18NStr.account_security_reminder_checkbox,
                default_val = false,
                call_back = function(val)
                    self.hallPopModel:SetBindMailNotNotice(val)
                end
            }
            UIHelper.ShowView(UIViewDef.CommonConfirm,content,function()
                UIHelper.ShowView(UIViewDef.Activity,bind_act)
            end,nil,nil,ok_txt,nil,false,true,title,toggleParams)
        end
        item.info = {}
        self:AddPopupAction(item)
        
    end
end

function M:CheckEmialLoginPop()
    --弹出范围：对原是游客登录，后续绑定了邮箱，但依然使用游客登录该UID的用户弹出
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    local isGuestLogin = loginModel:IsGuestLogin()
    local is_first_times_login = false 
    local now = os.time()
    local cur_time = os.date("%Y/%m/%d", now)
    local save_time = csharp.PlayerPrefs.GetString(PrefsKey.pop_first_login_day_by_guest,"0")
    local hour_m_5 = tonumber(os.date("%H", now))
    if save_time ~= cur_time and hour_m_5 >= 5 then
       is_first_times_login = true
       if isGuestLogin then
          csharp.PlayerPrefs.SetString(PrefsKey.pop_first_login_day_by_guest,cur_time)
       end
    end

    local login_data = loginModel:GetLoginData()

    local change_emial_login_state = true
    for k,v in pairs(login_data.tokenTypes or {}) do
        if v == 100 then
            change_emial_login_state = false
            break
        end
    end

    local user_data = self.playerModel:GetUserData()
    local last_time = 1790279940
    local cur_time = CommonHelper.GetCurrSrvTime()
    local is_android = csharp.Application.platform == csharp.RuntimePlatform.Android
    if is_first_times_login and isGuestLogin and change_emial_login_state and user_data.email ~= "" and cur_time <= last_time and  is_android then
        local mail = string.format("<color=#47B2FF>%s</color>",user_data.email)
        local msg = string.format(i18NStr.popup_guest_to_email,mail)
        local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
        CommonHelper.GameFlowLog("login_guest_email_popup",my_user_id,user_data.email)
        UIHelper.ShowView(UIViewDef.CommonConfirm,msg,function ()
            csharp.NativeBridge.CopyTextToClipboard(user_data.email)
            SoundManager.StopAudioByType(SoundType.Voice)
            ServerConnecter.StopConnect()
            self.hallPopModel:SetPopEmialLogin(true)
            GameModules.ModelMgr:GetModel(EModelType.Login):SetLastLoginType(EnumDefine.UserTokenType.Unknown)
            GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
        end,nil,nil,i18NStr.popup_guest_to_email_btn,nil,nil,true)
    end
end


--公告弹出判断
function M:CheckPublicPop()
    if CommonHelper.CheckNewUser24() then
        return
    end
    local user_message_data = GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):GetUserMessageData()
    if user_message_data ~= nil then
        local noticePopList = user_message_data.noticePopList
        local aim_data
        for k,v in pairs(noticePopList or {}) do
            if v.type == EnumDefine.NoticeType.Activity then
                aim_data = v
                break
            end
        end
        if aim_data == nil and noticePopList ~= nil and #noticePopList > 0 then
            aim_data = noticePopList[1]
        end
        if aim_data ~= nil then

            local item = {}
            item.action = function()
                UIHelper.ShowView(UIViewDef.Notice, aim_data.type, aim_data)
            end
            item.info = {pop_type = EPopUpType.Notice}
            self:AddPopupAction(item)
        end
    end
end

--特殊的礼包
function M:CheckSpecialPackPop()
    if CommonHelper.CheckNewUser24() then
        return
    end
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local aim_pop_data = nil
    local cfg = {
        {   --一般礼包弹出在这配置即可
            key = "special_gft_bunny_pop_20261113",
            bags = {
                EnumDefine.SpecialPackType.HyzSpS5,
            }
        },
    }
    aim_pop_data = self:GetSpecialPackPop(cfg)
    --异世界集章卡签到参与强绑定...
    local aw_pop_data = self.anotherWorldStampModel:GetSignInDisplayData()
    local aw_pop = true
    if aim_pop_data then
        aw_pop = false
        local item = {}
        item.action = function()
            UIHelper.ShowView(UIViewDef.SpecialPack, false,aim_pop_data.bagType)
            csharp.PlayerPrefs.SetInt(aim_pop_data.key,1)
            if aw_pop_data then
                CommonHelper.ShowReward(aw_pop_data,nil,"aw_reward_logo")
                self.anotherWorldStampModel:SetSignInDisplayData(nil)
            end
        end
        item.info = {pop_type = EPopUpType.SpecialPack}
        self:AddPopupAction(item)
    end

    if aw_pop then
        if aw_pop_data then
            --弹出集章卡签到
            local item = {}
            item.action = function()
                UIHelper.ShowView(UIViewDef.SpecialPack, false,EnumDefine.SpecialPackType.AnotherWorldStamp)
            end
            item.info = {pop_type = EPopUpType.SpecialPack}
            self:AddPopupAction(item)
        else
            local such_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.AnotherWorldStamp)
            if such_pack then
                local view_done = self.anotherWorldStampModel:GetIsViewPack()
                if not view_done then
                    local item = {}
                    item.action = function()
                        UIHelper.ShowView(UIViewDef.SpecialPack, false,EnumDefine.SpecialPackType.AnotherWorldStamp)
                    end
                    item.info = {pop_type = EPopUpType.SpecialPack}
                    self:AddPopupAction(item)
                end
            end
        end
    end
end

--额外弹出逻辑  新手引导刚结束不弹，老用户不弹，弹过一次了的不弹
function M:CheckNewUserSpecialPackPop()
    local guide_stage = GameModules.ModelMgr:GetModel(EModelType.Guide):GetGuideStage()
    if guide_stage and guide_stage >= 10 then
        return
    end
    local isNewUser = CommonHelper.CheckNewUser24()
    if not isNewUser then
        return
    end
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local playerId = playerModel:GetUserID()
    local newUserPopGift = csharp.CryptoPrefs.GetInt("newUserPop_gift"..playerId,0)
    if newUserPopGift == 0 then
        if CommonHelper.IsSpecialPackOpen() and CommonHelper.IsSpecialPackBuy()  then
            local item = {}
            item.action = function()
                --专项引荐获取
                UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.NewPoolGift)
                csharp.CryptoPrefs.SetInt("newUserPop_gift"..playerId,1)
            end
            item.info = {pop_type = EPopUpType.SpecialPack}
            self:AddPopupAction(item)
        end
    end
end

--新手礼包强弹
function M:CheckNewUserGiftPop()
    --新手礼包强弹
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local newGiftPopItemInfo = activityModel:CheckNewGiftPop()
    if newGiftPopItemInfo then
        self:AddPopupAction(newGiftPopItemInfo)
    end
end

--SP升级礼包强弹
function M:CheckSpUpgradeGiftPop()
    --新手礼包强弹
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local spUpgradeGiftPopItemInfo = activityModel:CheckSpUpgradeGiftPop()
    if spUpgradeGiftPopItemInfo then
        self:AddPopupAction(spUpgradeGiftPopItemInfo)
    end
end

--加入高级队长组手弹窗
function M:CheckSeniorAssistantPop()
    local need_pop = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.SeniorAssistant)
    local has_insert = self.hallPopModel:GetPopService()
    if need_pop and (not has_insert) then
        local item = {}
        item.action = function()
            UIHelper.ShowView(UIViewDef.CustomerService)
        end
        item.info = {}
        self:AddPopupAction(item)
        self.hallPopModel:SetPopService(true)
        return true
    end
end

----特别签到
function M:CheckSpecialSignPop()
    local normalSignActivityData = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.NormalSign)
    if normalSignActivityData then
        if normalSignActivityData.pop then
            local item = {}
            item.action = function()
                UIHelper.ShowView(UIViewDef.ActivityNormalSign)
            end
            item.info = {}
            self:AddPopupAction(item)
        end
    end
end

function M:OnCmdUserRedDot(_,is_http)

    if self.is_from_login and self.is_get_red_msg == false then
        if self.init_pop then         
            --这里补充一条，asbtest
            local pop  = self:CheckCustomerPop()
            local flag = self:CheckAbTestPop()
            local pop2 = self:CheckSeniorAssistantPop()
            --is top view?
            if GameModules.UIMgr:IsNearTopView(UIViewDef.Hall.viewName) and self.popup_actions and #self.popup_actions > 0 then
                self:DoPopupActions()
            end
        else
            local pop  = self:CheckCustomerPop()
            local flag = self:CheckAbTestPop()
            local pop2 = self:CheckSeniorAssistantPop()
        end
    end
    self.is_get_red_msg = true
end

function M:CheckCustomerPop()
    local red = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.CustomerChatActive)
    if red then
        
        if self.pop_customer_win then
            return
        end
        self.pop_customer_win = true
        local item = {}
        item.action = function()
            local tip = i18NStr.ASSISTANT_POPUP_1
            CommonHelper.GameFlowLog("common_online_assistant_popup_display")
            UIHelper.ShowView(UIViewDef.CommonConfirm,tip,function ()
                CommonHelper.GameFlowLog("common_online_assistant_popup_click_1")
                UIHelper.ShowView(UIViewDef.CustomerSystem)
            end,function()
                CommonHelper.GameFlowLog("common_online_assistant_popup_click_2")
            end,nil,i18NStr.ASSISTANT_POPUP_4,i18NStr.ASSISTANT_POPUP_3)
            self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.CustomerChatActive})
        end
        item.info = {}
        self:AddPopupAction(item)
        return true
    end
end

--检查ai 突围挑战赛的弹窗
function M:ChenAiChallengePop()

    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player);
    local curWeek,startTime =self.activityModel:GetAIChallengeWeek()
    local isPop=false
    if curWeek >0 then
        --判断本周是否有弹出过
        --key的组成：playerId_startTime_curWeek
        local weekKey="AiChallengeActivity_"..playerModel:GetUserID()..startTime..curWeek
        --log(weekKey)
        local newShow = CommonHelper.GetLocalNewTagShow(weekKey,1)
        if newShow then
            local item ={}
            item.action=function()
                --显示活动弹窗
                UIHelper.ShowView(UIViewDef.ActivityAIChallengePop,function()
                    CommonHelper.SetLocalNewTagState(weekKey,1)
                end)
                
                self.activityModel.isReadyPopAiChallengePop=false
            end
            item.info={}
            --logError("11111")
            self.activityModel.isReadyPopAiChallengePop=true
            self:AddPopupAction(item)
            isPop=true
        end
    end

    local aiChallengeData=self.activityModel:GetActivityData(EnumDefine.ActivityType.AIChallenge)
    local stageLevel= playerModel:GetHomeUserBaseData(4).stageLevel
    local threeStageL=playerModel:GetHomeUserBaseData(3).stageLevel
    if  threeStageL >stageLevel then
        stageLevel=threeStageL
    end
    local stageKey="AiChallengeActivity_stage_"..playerModel:GetUserID()
    if self.activityModel:CheckActIsStart(aiChallengeData) then
        if  stageLevel>= 14 then
            --如果我进来大厅 等级就大于17  就默认已经弹过了
            CommonHelper.SetLocalNewTagState(stageKey,1)
        else
            csharp.PlayerPrefs.DeleteKey(stageKey)
            csharp.CryptoPrefs.DeleteKey(stageKey)
        end
    end
end


function M:CheckBleedPop()
    local isNewUser = CommonHelper.CheckNewUser24()
    if isNewUser then
        return
    end
    --弹过没有
    local bleedMahjongModel = GameModules.ModelMgr:GetModel(EModelType.BleedMahjongModel)
    if not bleedMahjongModel:IsBleedPop() then
        return
    end
    
    local item = {}
    item.action=function()
        bleedMahjongModel:DoneBleedPop()
        UIHelper.ShowView(UIViewDef.BleedPop)
    end
    item.info = {}
    self:AddPopupAction(item)
end

--检查ai 弹窗段位检查
function M:ChenAiChallengePopByStage()

    local playerModel=GameModules.ModelMgr:GetModel(EModelType.Player);
    --判断段位是否达到活动标准
    local aiChallengeData=self.activityModel:GetActivityData(EnumDefine.ActivityType.AIChallenge)
    local stageLevel= playerModel:GetHomeUserBaseData(4).stageLevel
    local threeStageL=playerModel:GetHomeUserBaseData(3).stageLevel
    if  threeStageL >stageLevel then
        stageLevel=threeStageL
    end
    --logError("stageLevel:"..tostring(stageLevel))
    --logError("stageLevelLimit:"..tostring(aiChallengeModel.ActivityData.stageLevelLimit))
    local stageCheckOk=false
    local stageKey="AiChallengeActivity_stage_"..playerModel:GetUserID()
    if self.activityModel:CheckActIsStart(aiChallengeData) then
        if  stageLevel>= 14 then
            stageCheckOk=csharp.PlayerPrefs.GetInt(stageKey,0) == 0
            if stageCheckOk then
                CommonHelper.SetLocalNewTagState(stageKey,1)
                local item ={}
                item.action=function()
                    --显示活动弹窗
                    UIHelper.ShowView(UIViewDef.ActivityAIChallengePop,function()

                    end)
                    self.activityModel.isReadyPopAiChallengePop=false
                end
                item.info={}
                --logError("2222222")
                self.activityModel.isReadyPopAiChallengePop=true
                self:AddPopupAction(item)
            end
        else
            csharp.PlayerPrefs.DeleteKey(stageKey)
            csharp.CryptoPrefs.DeleteKey(stageKey)
        end
    end

end

function M:CheckOVLoginAward(is_first_times_login)
    local ovLoginData = self.activityModel:GetActivityData(EnumDefine.ActivityType.OVLoginAward)

    ---@type OVModel
    local ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    if ovLoginData and ovLoginData.pop and ovModel:IsShowLoginAwardPop() and (is_first_times_login or ovModel:IsFirstOpenLoginAwardPop()) then
        local item = {}
        item.action = function()
            UIHelper.ShowView(UIViewDef.OVLoginAward)
        end
        item.info = {}
        self:AddPopupAction(item)
        ovModel:SetNotFirstOpenLoginAwardPop()
    end
end

function M:CheckResplendentLadderTop1DailyPopup()
    ---@type ResplendentLadderModel
    local resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    local popupData = resplendentLadderModel:GetTop1DailyPopupData()
    if popupData == nil or UIHelper.IsViewShow(UIViewDef.ResplendentLadderTop1DailyPopup) then
        return
    end

    local item = {}
    item.info = {pop_type = UIViewDef.ResplendentLadderTop1DailyPopup.viewName}
    if self:CheckIsHavePop(item, item.info.pop_type) then
        return
    end
    item.action = function()
        -- 在 ShowView 前统一获取并校验当前账号的最新有效记录，失效时直接跳过。
        -- 使用最新数据替代入队快照，View 激活后无需再因数据变化而关闭。
        local currentData = resplendentLadderModel:GetTop1DailyPopupData()
        if currentData ~= nil and not UIHelper.IsViewShow(UIViewDef.ResplendentLadderTop1DailyPopup) then
            UIHelper.ShowView(UIViewDef.ResplendentLadderTop1DailyPopup, currentData)
            if UIHelper.IsViewShow(UIViewDef.ResplendentLadderTop1DailyPopup) then
                resplendentLadderModel:MarkTop1DailyPopupShown(currentData)
                return
            end
        end
        -- 本条因过期或未成功打开而跳过时，继续当前大厅的剩余队列。
        -- 队列可能从上一次大厅恢复，不能继续使用已释放的组件实例。
        local hallPopup = self.componentOwner:GetComponent(EHallCmptType.HallPopup)
        hallPopup:DoPopupActions(true)
    end
    self:AddPopupAction(item)
end

---获取特别推荐的弹出配置
function M:GetSpecialPackPop(cfg)
    local aim_pop_data = nil
    for k,v in pairs( cfg ) do

        local has_pop = csharp.PlayerPrefs.GetInt(v.key,0)
        if has_pop == 0 then
            for _,btype in pairs(v.bags or {}) do
                local bag = self.activityModel:GetSpecialPackByType(btype)
                if bag then
                    aim_pop_data = { key = v.key ,bagType = btype}
                    break
                end
            end
        end
    end
    return aim_pop_data
end

--检测每日签到
function M:CheckDaySign(isNormal)
    if self.noamlSignItem and isNormal == nil then
        self:AddPopupAction(self.noamlSignItem)
        self.noamlSignItem = nil
        return
    end
    if self.activityModel.isReadyPopSign then
        return
    end
    local activity_list_data = self.activityModel:GetActivityList()
    --是否有签到活动
    if activity_list_data ~= nil and #activity_list_data > 0 then
        for k,activity_data in pairs(activity_list_data or {}) do
            --不考虑弹出类型何和方式
            if activity_data.activityType == EnumDefine.ActivityType.Sing then
                local signResult = activity_data.signActivityList[1].signResult
                if signResult ~= nil then
                    local has_reward = false
                    for __, status in ipairs(signResult.signStatusList) do
                        if status == EnumDefine.TaskStatus.Finish or status ==  EnumDefine.TaskStatus.Todo then
                            has_reward = true
                            break
                        end
                    end
                    if not has_reward then
                        for __, status in ipairs(signResult.persistentStatusList) do
                            if status ==  EnumDefine.TaskStatus.Finish then
                                has_reward = true
                                break
                            end
                        end
                    end

                    if has_reward and self.activityModel.loginSignActivityId == nil then
                        self.activityModel.isReadyPopSign = true
                        self.activityModel.loginSignActivityId = activity_data.activityId --登录签到保底，有意外情况打断的话，回到主界面额外检测一次
                        local item = {}
                        item.action = function()
                            if not self.activityModel.loginSignActivityId and not self.activityModel.is_nextday_popup then
                                self.activityModel.isReadyPopSign = false
                                return
                            end
                            --UIHelper.ShowView(UIViewDef.Activity, activity_data,true)
                            UIHelper.ShowView(UIViewDef.SignPop, activity_data)
                            self.activityModel.isReadyPopSign = false
                        end
                        item.info = {pop_type = EPopUpType.SignPop, activity_data = activity_data}
                        if isNormal then
                            self.noamlSignItem = item
                        end
                        self:AddPopupAction(item)
                    end
                end
            end
        end
    end
end

function M:OnUserMessage(data)
    self.get_message_num = self.get_message_num + 1
    if self.get_message_num >= self.total_message_num then
        if self.is_waiting_popup then
            self:InitPopupWindows()
        else
            self:TryRePopOtherAction() 
        end
    end
end

function M:OnGetRoleInfo()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_list_data = activityModel:GetActivityList()
    local has_vam_act = false
    for k,v in pairs(activity_list_data or {}) do
        if v.activityType == EnumDefine.ActivityType.VamAvatar then
            has_vam_act = true
            break;
        end
    end

    if has_vam_act then
        activityModel:activityList()
    end
end

function M:OnActivityList()
    
    --燃魂活动如果存在，检测是否有未完成的战斗
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_list_data = activityModel:GetActivityList()
    --按顺序弹框
    if activity_list_data ~= nil and #activity_list_data > 0 and not self.is_req_unfinish_room then
        local activityCount = #activity_list_data
        for i = activityCount, 1, -1 do
            local activity_data = activity_list_data[i]
            if activity_data.activityType == EnumDefine.ActivityType.Challenge then
                GameModules.ModelMgr:GetModel(EModelType.ChallengeModel):arenaRoomUnfinishedInfo(activity_data.activityId)
            elseif activity_data.activityType == EnumDefine.ActivityType.Xmas then
                GameModules.ModelMgr:GetModel(EModelType.ChristmasModel):xmasUnfinishedInfo(activity_data.activityId)
            elseif activity_data.activityType == EnumDefine.ActivityType.NewYear then
                --自动弹框
                self.total_message_num = self.total_message_num + 1
                activityModel:getNewYear(activity_data.activityId)
            elseif activity_data.activityType == EnumDefine.ActivityType.AnniversarySign then
                --自动弹框
                activityModel:getAnniversary(activity_data.activityId)
            end
        end
        self.is_req_unfinish_room = true
    end
    
    self.get_message_num = self.get_message_num + 1
    if self.get_message_num >= self.total_message_num then
        if self.is_waiting_popup then
            self:InitPopupWindows()
        else
            self:TryRePopOtherAction()
        end
    end
    --不是从登录进来也检测签到
    self:CheckDaySign(true)
end

function M:OnUserTask(data)
    self.get_message_num = self.get_message_num + 1
    if self.get_message_num >= self.total_message_num then
        if self.is_waiting_popup then
            self:InitPopupWindows()
        else
            self:TryRePopOtherAction() 
        end
    end
    self.is_get_task_data = true
end

function M:OnSpecialBag(data)
    self.get_message_num = self.get_message_num + 1
    if self.get_message_num >= self.total_message_num then
        if self.is_waiting_popup then
            self:InitPopupWindows()
        else
            self:TryRePopOtherAction()
        end
    end
end

--这个用来弹出没有弹完的内容
function M:TryRePopOtherAction()
    if self.re_waiting_popup then
        self.re_waiting_popup = false
        local pop_actions = self.hallPopModel:GetPopActions()
        if pop_actions and #pop_actions > 0 then
            self.popup_actions = pop_actions
            local showeds = GameModules.UIMgr:GetShowedView()
            local count = 0
            for view_name,v in pairs(showeds) do
                if v:IsShowed() and view_name ~= "MatchingStatusView" then
                    count = count + 1
                end
            end    
            if count <= 1 then
                self:DoPopupActions()
            end  
        end
    end
end

function M:OnUserTaskFinish()
    self.taskModel:userTask()
end

function M:CheckSignOpen()
    if self.activityModel.is_nextday_popup then-- or self.activityModel.loginSignActivityId then
        --self.activityModel.is_nextday_popup = false
        local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.Sing)
        if activity_data then
            local item = {}
            item.action = function()
                UIHelper.ShowView(UIViewDef.SignPop, activity_data)
            end
            item.info = {pop_type = EPopUpType.SignPop}
            self:AddPopupAction(item)
            return true
        end
        --activityModel:receiveSignAward(activityModel.nextday_sign_activityId, nil, EnumDefine.AwardType.All)
    end
end

function M:TryPopNewUserGift()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    if activityModel.popNewUserGift then
        local item = {}
        item.action = function()
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.NewPoolGift)
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local playerId = playerModel:GetUserID()
            csharp.CryptoPrefs.SetInt("newUserPop_gift"..playerId,1)
            activityModel.popNewUserGift = false
        end
        item.info = {pop_type = EPopUpType.SpecialPack}
        self:AddPopupAction(item)
        return true
    end
end

function M:TryPopCustomerWin()
    local popModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
    local has_insert = popModel:GetPopService()
    if popModel:GetPopCustomWinShow() and (not has_insert) then
        local item = {}
        item.action = function()
            local popModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
            local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
            local is_pop = redDotModel:GetRedDotState(EnumDefine.RedPointEnum.SeniorAssistant)
            if is_pop  then
                UIHelper.ShowView(UIViewDef.CustomerService)
            end
            popModel:SetPopCustomWinShow(false)
        end
        item.info = {}
        self:AddPopupAction(item)
        return true
    end
end

--回到主界面的一些特殊弹窗触发，需要先加入队列后延时1s执行弹出
function M:OnReturnMainPop(popDatas)
    if popDatas == nil or #popDatas <= 0 then
        return
    end
    local isNeedPopWindows = false
    for i,v in pairs(popDatas) do
        local isNeedPop = false
        if v == EnumDefine.HallReturnPopType.Sign then
            isNeedPop = self:CheckSignOpen()
        elseif v == EnumDefine.HallReturnPopType.CustomerWin then
            isNeedPop = self:TryPopCustomerWin()
        elseif v == EnumDefine.HallReturnPopType.NewUserGift then
            isNeedPop = self:TryPopNewUserGift()
        end
        if isNeedPop then
            isNeedPopWindows = true
        end
    end
    if isNeedPopWindows then
        self.isHallDoPop = true
        GameModules.UIMgr:ShowMask(true) --禁止点击
        self.timerTable:Clear()
        self.timerTable:Append(function()
            self.isHallDoPop = false
            GameModules.UIMgr:ShowMask(false)
            self:DoPopupActions(true)
        end,0.8,1)
    end

end

function M:OnViewClose(viewName)
    if UIHelper.IsViewShow(UIViewDef.Hall) then
        local showeds = GameModules.UIMgr:GetShowedView()
        local count = 0
        for view_name,v in pairs(showeds) do
            if v:IsShowed() and view_name ~= "GMNewView" and view_name ~= "MatchingStatusView" and view_name ~= "LiveModelTagView" then
                count = count + 1
            end
        end
        if count <= 1 and not self.isHallDoPop then --主界面返回界面会触发一次，这里就不要触发了
            self:DoPopupActions()
        end
    end
end

function M:OnActivityTabChange(activity_data)
    --检查是否已经弹出界面， 则不用再重复弹出(某些活动玩家手动切换过)
    if self.popup_actions ~= nil and #self.popup_actions > 0 then
        for i = #self.popup_actions, 1, -1 do
            local action_info = self.popup_actions[i]
            if action_info.info ~= nil and action_info.info.pop_type == EPopUpType.Activity then
                --活动外框
                if action_info.info.activity_data.activityType == activity_data.activityType then
                    table.remove(self.popup_actions, i)
                end
            end
        end
    end
end

function M:OnArenaRoomUnfinishedInfo(data)
    if data ~= nil and data.has then
        local activity_data =  GameModules.ModelMgr:GetModel(EModelType.Activity):GetAimActivityByType(EnumDefine.ActivityType.Challenge)
        UIHelper.ShowView(UIViewDef.ActivityChallengeMain,activity_data)
    end
end

function M:OnxmasUnfinishedInfo(data)
    if data then
        --local activity_data =  GameModules.ModelMgr:GetModel(EModelType.Activity):GetAimActivityByType(EnumDefine.ActivityType.Xmas)
        --UIHelper.ShowView(UIViewDef.ActivityChristmasMain,activity_data)
    end
end

function M:OnGetNewYear(data)
    --local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ----如果没有签到，自动弹框
    --local data = activityModel:GetNewYearData()
    --if data == nil then
    --    return
    --end
    ----1未签到
    --if data.signStatus == 1 then
    --    UIHelper.ShowView(UIViewDef.ActivityNewYear, activityModel:GetActivityData(EnumDefine.ActivityType.NewYear))
    --end
    self.get_message_num = self.get_message_num + 1
    if self.get_message_num >= self.total_message_num then
        if self.is_waiting_popup then
            self:InitPopupWindows()
        else
            self:TryRePopOtherAction()
        end
    end
end

function M:OnGetAnniversary( ... )
    if GameModules.ModelMgr:GetModel(EModelType.Guide):GetIsGuide() then
        return
    end
    if not self.is_from_login then
        return
    end
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    --如果没有签到，自动弹框
    local data = activityModel:GetAnniversaryData()
    if data == nil then
        return
    end
    --1未签到
    if data ~= nil and data.isCanSign == true then
        UIHelper.ShowView(UIViewDef.AnniversarySign, activityModel:GetActivityData(EnumDefine.ActivityType.AnniversarySign))
    end
end

function M:CheckPopDone()
    
    return self.popup_actions == nil or #self.popup_actions <= 0
end

return M
