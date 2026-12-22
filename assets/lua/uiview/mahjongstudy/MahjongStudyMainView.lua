--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/5 14:31:59
    Comment: 
]]
local MultiToggleComp        = require "UIView.Common.MultiToggleComp"
local IndependentPage        = require "UIView/MahjongStudy/IndependentPage"
local SimulationPage         = require "UIView/MahjongStudy/SimulationPage"
local ContestPage            = require "UIView/MahjongStudy/ContestPage"
local TestPage               = require "UIView/MahjongStudy/TestPage"
local PaiXiaoPage            = require "UIView/MahjongStudy/PaiXiaoPage"
local PracticePreparationBtn = require "UIView/Guide/PracticePreparationBtn"
local TimerTable             = require "Common/TimerTable"
local UIViewBase             = require "Modules/UIView/UIViewBase"
local M                      = class(UIViewBase)

local greyColor = Color.New(133 / 255,179 / 255,202 / 255,1)
local normalColor = Color.New(255 / 255,234 / 255,128 / 255,1)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder         = self.uiElemsBinder
    self.uiResLoaderCmptCache   = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel      = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.bagpackModel           = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.redTreeModel           = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.redDotModel            = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.independentPage        = IndependentPage.new(uiElemsBinder.page1, self.uiResLoaderCmptCache, self)
    self.simulationPage         = SimulationPage.new(uiElemsBinder.page2, self.uiResLoaderCmptCache, self)
    self.contestPage            = ContestPage.new(uiElemsBinder.page3,self.uiResLoaderCmptCache,self)
    self.testPage               = TestPage.new(uiElemsBinder.page4,self.uiResLoaderCmptCache,self)
    self.paiXiaoPage            = PaiXiaoPage.new(uiElemsBinder.page5,self.uiResLoaderCmptCache,self)
    self.show_tab               = MultiToggleComp.new(uiElemsBinder.tabs, 1, nil, self.OnChangeTab, self)
    self.my_user_id             = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.timerTable             = nil
    self.select_tab_idx         = 1
    self.sign_cfg               = nil
    self.signed_data            = {}
    self.countDownTimer         = nil
    self.show_bubble            = false
    self.ready_play_signed      = false
    self.old_ready_idx          = nil
    self.jumpids                = {}
    self.from_table             = false
    self.try_rank_aim           = false
    self.in_guide               = false
    self.practicePreparationBtn = PracticePreparationBtn.new(uiElemsBinder.practicePreparationBtn)
end

function M:OnShow(tab_idx,from_table,sub_idx)
    self.from_table = from_table
    self.timerTable = TimerTable.new()
    self.mahjongStudyModel:SetMyUserId(self.my_user_id)
    self:OnMjPracticeHome()
    self.mahjongStudyModel:mjPracticeHome()
    self.mahjongStudyModel:readPracticeGame()

    self.mahjongStudyModel:mjPracticeBatttleRank(8,1,0,0,100)
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.ZhiQueView)
    if tab_idx == 2 or tab_idx == 3 then
        self:SwitchPage(tab_idx)
    end
    
    self.sub_idx = sub_idx
    self:PlayActMusic()
    CommonHelper.GameFlowLog("aciton_academy_display")
    self:RegisterRed(RedEnumDefine.RedName.MahjongStudyTask,self.uiElemsBinder.contestRedPoint)
    self:RegisterRed(RedEnumDefine.RedName.MahjongStudyDaily,self.uiElemsBinder.giftRedPoint)
    self:RegisterRed(RedEnumDefine.RedName.MahjongStudyExchange,self.uiElemsBinder.exchangeRedPoint)
    self:RegisterRed(RedEnumDefine.RedName.MahjongStudyPx,self.uiElemsBinder.pxRedPoint)
    self:OnCMDRefreshCurrency()

    --是否触发引导
    local state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.MjBattleGuidePoint)
    if state then
        UIHelper.ShowView(UIViewDef.MahjongStudyGuide)
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.MjBattleGuidePoint,false)
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.MjBattleGuidePoint})
    end
end

function M:SwitchPage(tab_idx)
    self.show_tab:SetSelect(tab_idx)
    self:OnChangeTab(tab_idx)
end

function M:PlayActMusic()
    local bg_name = "bgm_newcaptain"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
end


--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.stateBtn, self.OnClickState)
    UITools.AddSelfClickHandle(self, uiElemsBinder.giftBtn, self.OnClickGift)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.dataBtn, self.OnClickData)
    UITools.AddSelfClickHandle(self, uiElemsBinder.termBtn, self.OnClickTerm)
    UITools.AddSelfClickHandle(self, uiElemsBinder.newbieAreaBtn, self.OnClickNewbieAreaBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.coinBg, self.OnClickCoinBg)
    UITools.AddSelfClickHandle(self, uiElemsBinder.coinAddBtn, self.OnClickCoinAdd)
    
    Event.AddSelfListener(self, NetEvt.mjPracticeHome, self.OnMjPracticeHome)
    Event.AddSelfListener(self, NetEvt.mjPracticeSignReceive, self.OnMjPracticeSignReceive)
    Event.AddSelfListener(self, NetEvt.readPracticeGame,self.OnReadPracticeGame)
    Event.AddSelfListener(self, NetEvt.startPracticeGame,self.OnStartPracticeGame)
    Event.AddSelfListener(self, NetEvt.mjPracticeEnd,self.OnMjPracticeEnd)
    Event.AddSelfListener(self, NetEvt.getMjPracticeUser,self.OnGetMjPracticeUser)
    Event.AddSelfListener(self, NetEvt.cmd_mj_practice_unlock,self.OnCmdMjUnLock)
    Event.AddSelfListener(self, NetEvt.mjPracticeBattleInfo,self.OnMjPracticeBattleInfo)
    Event.AddSelfListener(self, NetEvt.mjPracticeBattleWeeklyAward,self.OnMjPracticeBattleWeeklyAward)
    Event.AddSelfListener(self, NetEvt.mjPracticeBattleMatch,self.OnMjPracticeBattleMatch)
    Event.AddSelfListener(self, NetEvt.mjPracticeBattleCancelMatch,self.OnMjPracticeBattleCancelMatch)
    Event.AddSelfListener(self, NetEvt.mjPracticeBatttleRank,self.OnMjPracticeBatttleRank)
    Event.AddSelfListener(self, NetEvt.cmd_mj_practice_battle_match_ok, self.OnCmdMjPracticeBattleMatchOK)
    Event.AddSelfListener(self, NetEvt.mjPracticeGuideEnd,self.OnMjPracticeGuideEnd)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self, NetEvt.mjPracticeGuideStart, self.OnMjPracticeGuideStart)
    Event.AddSelfListener(self, InternalEvt.check_dora_jump,self.OnCheckDoraJump)
    Event.AddSelfListener(self, InternalEvt.mahjong_check_end,self.OnMahjongCheckEnd)
    Event.AddSelfListener(self, InternalEvt.mahjong_pk_end_inprocess,self.OnMahjongPkEndInProcess)
    Event.AddSelfListener(self, InternalEvt.mahjong_study_tosign, self.OnMahjongStudyToSign)
    Event.AddSelfListener(self, InternalEvt.mahjong_qa_end_inprocess, self.OnMahjongAaEndInprocess)
    Event.AddSelfListener(self, InternalEvt.mahjong_px_qa_end, self.OnMahjongPxQAEnd)
    uiElemsBinder.ignoreMask.onPointEvent = function()    
        uiElemsBinder.giftInfoPanel:SetActive(false)
        uiElemsBinder.ignoreMask.gameObject:SetActive(false)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:StopCountDownTimer()
    if self.timerTable then
       self.timerTable:Clear()
       self.timerTable = nil 
    end
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
    self.independentPage:Destroy()
    self.simulationPage:Destroy()
    self.practicePreparationBtn:Destroy()
    self.contestPage:Destroy()
    self.testPage:Destroy()
    self.paiXiaoPage:Destroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnChangeTab(idx,pre_idx)
    self.select_tab_idx = idx

    if idx == 1 then
        CommonHelper.GameFlowLog("study_academy_practise")
        self.simulationPage:HideOpeningItem()
    elseif idx == 2 then
        CommonHelper.GameFlowLog("study_academy_trainning")
    elseif idx == 3 then
        CommonHelper.GameFlowLog("study_academy_pk")
    end
    self.independentPage:SetActive(idx == 1)
    self.simulationPage:SetActive(idx == 2)
    self.contestPage:SetActive(idx == 3)
    self.paiXiaoPage:SetActive(idx == 4)
    if idx == 1 and self.in_guide then
        self.testPage:SetActive(true)
    else
        self.testPage:SetActive(false)
    end
    if idx == 3 then
        self.mahjongStudyModel:mjPracticeBattleInfo()
        self.contestPage:ReplayAnim()
    end
    self.uiElemsBinder.dataBtn:SetActive(idx == 2 or idx == 3)
end

function M:OnClickState()
    local main_page_data = self.mahjongStudyModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local sign_data = main_page_data.sign
    UIHelper.ShowView(UIViewDef.MahjongStudyState,self.sign_cfg,sign_data) 
    CommonHelper.GameFlowLog("study_academy_checkin")
    if sign_data.isSigned then
        CommonHelper.GameFlowLog("study_academy_checkin2",self.sign_cfg.idx)
    else
        CommonHelper.GameFlowLog("study_academy_checkin1",self.sign_cfg.idx)
    end
end

function M:OnClickGift()
    local main_page_data = self.mahjongStudyModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local signed_data = main_page_data.sign
    if signed_data.awardStatus == 1 then 
        --可领取
        local moduleID = main_page_data.user.moduleID
        self.mahjongStudyModel:mjPracticeSignReceive(moduleID)
    elseif signed_data.awardStatus == 0 then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.giftInfoPanel:SetActive(true)
        uiElemsBinder.ignoreMask.gameObject:SetActive(true)
        uiElemsBinder.giftInfoTxt.text = i18NStr.ai_study_academy_clockin_crates_no
    else
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.giftInfoPanel:SetActive(true)
        uiElemsBinder.ignoreMask.gameObject:SetActive(true)
        uiElemsBinder.giftInfoTxt.text = i18NStr.ai_study_academy_clockin_crates_yes
    end
end

function M:OnClickHelp()

    CommonHelper.GameFlowLog("study_academy_help")
    UIHelper.ShowView(UIViewDef.GameHelp,EnumDefine.HelpFromType.Other,true)
end

function M:OnClickRule()
    self.mahjongStudyModel:PopStudyHelp()
    CommonHelper.GameFlowLog("study_academy_description")

end

function M:OnClickData(go)
    if self.select_tab_idx == 2 then
        CommonHelper.GameFlowLog("study_academy_data")
        UIHelper.ShowView(UIViewDef.MahjongStudyData)
    else
        CommonHelper.GameFlowLog("study_academy_pk_data")
        UIHelper.ShowView(UIViewDef.MahjongStudyContestData)
    end
end

function M:OnClickTerm()
    CommonHelper.GameFlowLog("study_academy_Lexicon")
    UIHelper.ShowView(UIViewDef.MahjongGlossary)
end

function M:OnClickNewbieAreaBtn()
    UIHelper.ShowView(UIViewDef.NewbieAreaMajhongUpgradeStarted,2,false,true)
    CommonHelper.GameFlowLog("study_academy_introdcution");
end

function M:OnClickCoinBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.MahjongStudyCoin], pos)
end

function M:OnClickCoinAdd()
    csharp.PlayerPrefs.SetInt("mahjong_study_exchange1",1)
    self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.MahjongStudyExchange)
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.mahjongStudyExchange)
end


function M:OnMjPracticeHome(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local home_page_data = self.mahjongStudyModel:GetMainPageData()
    if home_page_data == nil then
        return
    end
    --uiElemsBinder.contestRedPoint:SetActive(home_page_data.isRedPoint)
    self.independentPage:Refresh(home_page_data,self.sub_idx)
    self.sub_idx = nil;
    --刷新签到信息
    self:RefreshSigned()
    local user_data = home_page_data.user
    if user_data.guideType == 0 then
        --进去引导
        if self.select_tab_idx == 1 then
            self.testPage:SetActive(true)    
        end
        self.in_guide = true
        return
    end
    self.in_guide = false
    --是否有引导未完成？
    local guide_data = home_page_data.unfinishedGuide
    if guide_data.guideID ~= "" then
        local guideID = guide_data.guideID
        UIHelper.ShowView(UIViewDef.MahjongStudyQA,true,true,nil,nil,guideID)
        return
    end

    if data ~= nil and self:TryShowPracticePreparationGuide() then
        return
    end

    --檢查簽到與否(确定是请求的才处理)
    if self.from_table and data then
        self:CheckPlaySignedAnim()
        self.from_table = false
    end
end

function M:TryShowPracticePreparationGuide(ignoreRefresh)
    if not ignoreRefresh then
        self.practicePreparationBtn:Refresh()
    end

    local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    if redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PracticePreparationOpenGuide) and not UIHelper.IsViewShow(UIViewDef.MahjongStudyTestResult) then
        redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.PracticePreparationOpenGuide})
        redDotModel:SetRedDot(EnumDefine.RedPointEnum.PracticePreparationOpenGuide,false)
        GameModules.ModelMgr:GetModel(EModelType.Guide):StartSpecialGuide(3007)
        return true
    end
    return false
end

function M:CheckPlaySignedAnim()
    local home_page_data = self.mahjongStudyModel:GetMainPageData()
    if home_page_data == nil then
        return
    end
    local old_unsigned_data = self.mahjongStudyModel:GetOldUnSignedData(self.my_user_id)
    if old_unsigned_data == nil then
        return
    end

    local new_data = home_page_data.sign
    if new_data.isSigned then
        if old_unsigned_data.count ~= new_data.count then
            --播放动画
            self.ready_play_signed = true
            UIHelper.ShowView(UIViewDef.MahjongStudySigned,old_unsigned_data,{count = new_data.count,signed = true},function()
                --回调
                self.ready_play_signed = false
                if self.old_ready_idx then
                    --有跳的动画要播
                    self:DoraJum(self.old_ready_idx,self.jumpids)
                else
                    if self.try_rank_aim then
                        self.contestPage:PlayRankAnim()
                        self.try_rank_aim = false
                    end
                end
            end)
            self.mahjongStudyModel:CleanOldUnSignedData(self.my_user_id)
        end
    end
end

function M:DoraJum(old_idx,idxs)
    if idxs == nil then
        return
    end
    if #idxs <= 0 then
        return
    end
    if old_idx >= idxs[#idxs] then
        return
    end
    --把dora放回原处,要设置状态，dora可能在跳的过程中变化形态
    local state = 0
    if old_idx >= 4 then
        state = 1
    end
    self.independentPage:SetDora(old_idx,state)
    self.independentPage:ScrollTo(old_idx)
    self.independentPage:DoraJumpTo(idxs)
    self.old_ready_idx = nil
end

function M:OnCheckDoraJump(is_in_guide,old_idx,idxs,disable_jump,try_rank_aim)

    self.try_rank_aim = try_rank_aim
    if not is_in_guide then
        self:CheckPlaySignedAnim()
    end
    --如果当前没有播签到动画
    if self.ready_play_signed == false then
        if self.try_rank_aim then
            self.contestPage:PlayRankAnim()
            self.try_rank_aim = false
        end
    end

    if disable_jump then --忽略跳跃动画
        return
    end

    --正在播签到动画
    if self.ready_play_signed then
        self.old_ready_idx = old_idx
        self.jumpids = idxs
    else
        self:DoraJum(old_idx,idxs)
    end    
end

function M:OnMahjongCheckEnd(isTestEnd)
    --引导结束后进来
    self.show_bubble = false
    self:RefreshSigned()
    self:TryShowPracticePreparationGuide(isTestEnd)
end

function M:OnMahjongPkEndInProcess()
    self.mahjongStudyModel:mjPracticeHome()
    if self.contestPage.is_active then
        self.mahjongStudyModel:mjPracticeBattleInfo()
    end
    self.mahjongStudyModel:mjPracticeBatttleRank(8,1,0,0,100,true)
end

function M:OnGetMjPracticeUser(data,req_data)
    --刷新数据
    self.mahjongStudyModel:mjPracticeHome()
    if self.contestPage.is_active then
        self.mahjongStudyModel:mjPracticeBattleInfo()
    end
end

function M:RefreshSigned()
    local uiElemsBinder = self.uiElemsBinder
    local home_page_data = self.mahjongStudyModel:GetMainPageData()
    if home_page_data == nil then
        return
    end
    local sign_data = home_page_data.sign
    --打卡
    if sign_data.isSigned then
        --已打卡
        local cfg = self.mahjongStudyModel:GetMahjongIconCfg(self.my_user_id,true)
        local icon_name = cfg.icon
        local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyMain",icon_name)
        uiElemsBinder.signDora.sprite = spr
        uiElemsBinder.keepTxt.text = string.format(i18NStr.ai_study_academy_clockin_days,sign_data.count)
        self.sign_cfg = cfg
        uiElemsBinder.stateInfoPanel:SetActive(false)
        uiElemsBinder.keepTxt.color = normalColor

    else
    --未打卡
        local cfg = self.mahjongStudyModel:GetMahjongIconCfg(self.my_user_id,false)
        local icon_name = cfg.icon
        local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyMain",icon_name)
        uiElemsBinder.signDora.sprite = spr
        uiElemsBinder.keepTxt.text = string.format(i18NStr.ai_study_academy_clockin_days,sign_data.count)
        self.sign_cfg = cfg
        uiElemsBinder.keepTxt.color = greyColor
        if self.show_bubble == false then
            self:StopCountDownTimer()
            uiElemsBinder.stateInfoPanel:SetActive(true)
            uiElemsBinder.stateInfoTxt.text = i18NStr[self.sign_cfg.content]
            self.countDownTimer = self.timerTable:Append(function ()
                uiElemsBinder.stateInfoPanel:SetActive(false)
            end,2,1)
            self.show_bubble = true
        end
    end

    --签到宝箱
    --uiElemsBinder.giftRedPoint:SetActive(sign_data.awardStatus == 1)
    if sign_data.awardStatus == 0 or sign_data.awardStatus == 1 then
        uiElemsBinder.giftOpened:SetActive(false)
        uiElemsBinder.giftNormal:SetActive(true)
    else
        --已经领取
        uiElemsBinder.giftOpened:SetActive(true)
        uiElemsBinder.giftNormal:SetActive(false)
    end
end

function M:StopCountDownTimer()
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
end

function M:OnMjPracticeSignReceive(data,req_data)
    if data == nil then
        return 
    end 
    --展示奖励
    local show_rewards = {}
    for k,v in pairs(data or {}) do
        local item = {itemId = v.itemId,num = v.count,category = v.category}
        table.insert(show_rewards,item)
    end
    CommonHelper.ShowReward(show_rewards)
    self:RefreshSigned()
end

function M:OnReadPracticeGame(data,req_data)

    local page_data = self.mahjongStudyModel:GetSimulationPageData()
    if page_data == nil then
        return
    end
    local cal_data = {}
    local four_play_data = {}
    local three_play_data = {}
    for k,v in pairs(page_data or {}) do
        if v.playerCount == 4 then
            local level = v.level
            if four_play_data[level] == nil then
                four_play_data[level] = {}
            end
            table.insert(four_play_data[level],v)
        end
        if v.playerCount == 3 then
            local level = v.level
            if three_play_data[level] == nil then
                three_play_data[level] = {}
            end
            table.insert(three_play_data[level],v)
        end
    end
    local res = {
        four = four_play_data,
        three = three_play_data
    }
   self.simulationPage:SetData(res)
end

function M:OnStartPracticeGame(data,req_data)
    --开始训练
end

--结束练习
function M:OnMjPracticeEnd(data,req_data)
    if req_data.open_new_chapter then
        UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,false,req_data.open_new_chapter)
    end
end

--选择最新解锁的item
function M:OnMahjongStudyToSign()
    local home_page_data = self.mahjongStudyModel:GetMainPageData()
    if home_page_data == nil then
        return
    end
    if self.select_tab_idx == 2 then
        self:SwitchPage(1)
    end
    local user_data = home_page_data.user
    local module_idx = user_data.moduleID
    self.independentPage:SetSelectItem(module_idx)
end

function M:OnMahjongAaEndInprocess()
    self.mahjongStudyModel:mjPracticeHome()
    if self.contestPage.is_active then
        self.mahjongStudyModel:mjPracticeBattleInfo()
    end
end

function M:OnMahjongPxQAEnd(is_px_stu,is_px_challenge)
    
end

function M:OnCMDRefreshCurrency()
    local uiElemsBinder = self.uiElemsBinder
    local ticketNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.MahjongStudyCoin)
    uiElemsBinder.coinText.text = FormatUtil.FormatAmout7(ticketNum)
end

function M:OnMjPracticeGuideStart(_,req_data)
     --开始水平测试
     self.in_guide = false
     if req_data.type == 1 then
        self.testPage:SetActive(false)
    else
        --测试
        self.testPage:SetActive(false)
        UIHelper.ShowView(UIViewDef.MahjongStudyQA,true,false,nil,nil,nil)
    end
end

function M:OnCmdMjUnLock()
    self.mahjongStudyModel:mjPracticeHome()
    if self.contestPage.is_active then
        self.mahjongStudyModel:mjPracticeBattleInfo()
    end
end

--pk数据获取
function M:OnMjPracticeBattleInfo()
    local data = self.mahjongStudyModel:GetPkData()
    self.contestPage:SetData(data)
end

--领取奖励
function M:OnMjPracticeBattleWeeklyAward(data,req_data,rewards)
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards) 
    end
    self.contestPage:RefreshTask()
end

--开始匹配
function M:OnMjPracticeBattleMatch(data,req_data)
    self.contestPage:RefreshMatch()
end

--取消匹配
function M:OnMjPracticeBattleCancelMatch(data,req_data)
    self.contestPage:RefreshMatch()
end

function M:OnMjPracticeBatttleRank(data,req_data)
    local rank_data = self.mahjongStudyModel:GetRankData()
    if rank_data == nil then
        return
    end
    self.contestPage:SetRankData(rank_data,req_data.play_rank_anim)
end

function M:OnCmdMjPracticeBattleMatchOK()
    self.contestPage:RefreshMatch()
end

function M:OnMjPracticeGuideEnd()
    if self.contestPage.is_active then
        self.mahjongStudyModel:mjPracticeBattleInfo()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ai_study_academy_name
    uiElemsBinder.helpTxt.text = i18NStr.HELP
    self.independentPage:UpdateLanguage()
    self.simulationPage:UpdateLanguage()
    self.contestPage:UpdateLanguage()
    self.testPage:UpdateLanguage()
    self.paiXiaoPage:UpdateLanguage()
end

return M
