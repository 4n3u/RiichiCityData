--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local DOTween = csharp.DOTween

local M = class(UIViewBase)





local rankSpecialBg={
    [1]="leftbottom_rankings_item_1st_frame",
    [2]="leftbottom_rankings_item_2nd_frame",
    [3]="leftbottom_rankings_item_3rd_frame"
}

local rankSpecialTag={
    [1]="leftbottom_rankings_item_1st_center_rankings_gamerankings_rankingslist_item1_icon_1st",
    [2]="leftbottom_rankings_item_2nd_center_rankings_gamerankings_rankingslist_item2_icon_2nd",
    [3]="leftbottom_rankings_item_3rd_center_rankings_gamerankings_rankingslist_item3_icon_3rd"
}

function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityAIChallengeMainBinder:UIViewBase
---@field exchangeShopBtn UnityEngine.GameObject
---@field personDataBtn UnityEngine.GameObject
---@field gameBtn UnityEngine.GameObject
---@field currencyIconImg UnityEngine.UI.Image
---@field currencyNumTxt UnityEngine.UI.Text
---@field backButton UnityEngine.GameObject
---@field ruleButton UnityEngine.GameObject
---@field viewList UnityEngine.UI.ListView
---@field remainTimeTxt UnityEngine.UI.Text
---@field selfRankObj UnityEngine.GameObject
---@field receiveTimeTxt UnityEngine.UI.Text
---@field gameTimeTxt UnityEngine.UI.Text
---@field currencyBg UnityEngine.GameObject
---@field redpoint UnityEngine.GameObject


---@class RankPlayer
---@field frameImg UnityEngine.UI.Image
---@field head UnityEngine.GameObject
---@field headImg UnityEngine.UI.Image
---@field frameImg UnityEngine.UI.Image
---@field specialRankImg UnityEngine.UI.Image
---@field rankTxt UnityEngine.UI.Text
---@field scoreTxt UnityEngine.UI.Text
---@field down_icon UnityEngine.GameObject
---@field up_icon UnityEngine.GameObject
---@field commNameShow UnityEngine.GameObject
---@field rankBg UnityEngine.GameObject
---@field animation UnityEngine.Animator
---@field rankAnimation UnityEngine.Animator
---@field shineFX UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivityAIChallengeMainBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type UIListView
    self.lisView=UIListView.new(self.uiElemsBinder.viewList,self.OnRankItemInit,self.OnRankItemUpdate,self)

end

function M:OnShow(activityData)
    CommonHelper.GameFlowLog("activity_aichallenge_display")
    local s_date=os.date("*t",  os.time())
    local todayYMD={year = s_date.year,month = s_date.month,day = s_date.day}
    local todayLocalKey=PrefsKey.aiChallenge_is_first_enter_melody.."_"..DateUtil.FormatDate(todayYMD)
    CommonHelper.SetLocalNewTagState(todayLocalKey,1)
    ---@type TimerTable
    self.timerTable=TimerTable.new();

    ---@type AIChallengeModel
    self.aiChallengeModel=GameModules.ModelMgr:GetModel(EModelType.AIChallengeModel)
    self.aiChallengeModel:aiChallengeActivityInfo(activityData.activityId)
    self.aiChallengeModel:aiChallengeRankAll(activityData.activityId)
    self.ActivityId=activityData.activityId
    ---@field activityStatus number ： 活动状态 0：正常、 1：公示期  2：活动结束 -1:未开始
    self.activityStatus=0;
    ---@field remainTimes number ：挑战次数
    self.remainTimes=0;
    ---@type PlayerModel
    self.playerModel=GameModules.ModelMgr:GetModel(EModelType.Player);
    ---@field selfLastRank number ：上一次打开界面时自身的排名
    self.selfLastRank=csharp.PlayerPrefs.GetInt(string.format("AIChangeLastRank_%s",self.playerModel:GetUserID()),0)
    ---@field selfRankChangeAnimTime number ： 自身排名变化，排名数字跳表动画播播放时长
    self.selfRankChangeAnimTime=1
    self.minStageLevel=17
    ---@type RankPlayer
    self.selfRankBinder=CommonHelper.GetUIElemBinder(self.uiElemsBinder.selfRankObj)
    UpdateBeat:Add(self.OnUpdate, self)
    --加载货币图标和数量
    local cfg_item=Configuration.item_config[EnumDefine.ItemID.AIChallengeExchangeCoin]
    self.uiElemsBinder.currencyIconImg.sprite=UIHelper.LoadItemIcon(cfg_item,0,self.uiResLoaderCmptCache)
    self.uiElemsBinder.gameTimeTxt.text=DateUtil.TransLocalTimeByStr(i18NStr.ai_study_challenge_time1_time)
    self.uiElemsBinder.receiveTimeTxt.text=DateUtil.TransLocalTimeByStr(i18NStr.ai_study_challenge_time2_time)
    self.uiElemsBinder.remainTimeTxt.text=string.format(i18NStr["ai_study_challenge_chance"],self.remainTimes)
    self:RefreshCurrency()
    self:CheckStatus()
    self.timerTable:Append(self.CheckStatus,1,-1,self)

end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    ---@type RankPlayer
    local selfRankBinder=CommonHelper.GetUIElemBinder(self.uiElemsBinder.selfRankObj)
    UITools.AddSelfClickHandle(self,selfRankBinder.head,self.OnClickSelfHead)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backButton,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.ruleButton,self.OnRuleTipsClick)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.ruleButton2,self.OnRuleTipsClick2)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.gameBtn,self.OnGameClick)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.personDataBtn,self.OnPersonClick)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.exchangeShopBtn,self.OnExchangeShopClick)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.currencyBg,self.OnClickCurrencyBg)

    Event.AddSelfListener(self,NetEvt.aiChallengeActivityInfo,self.aiChallengeActivityInfo)
    Event.AddSelfListener(self,NetEvt.aiChallengeRankAll,self.OnRankResp)
    Event.AddSelfListener(self,NetEvt.userAIGameDetailStats,self.OnAiGameDetailResp)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~=nil then
        self.timerTable:Clear()
        self.timerTable=nil
    end
    UpdateBeat:Remove(self.OnUpdate, self)
    local activityModel=GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder,self.uiResLoaderCmptCache)
    local defaultSize=30
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        defaultSize=28
    end
    for k,v in pairs(self.uiElemsBinder.adaptTxt) do
        v.fontSize=defaultSize
    end

end

function M:OnUpdate()
    if  self.startPlayScoreAnim then
        local isOver=false
        local time = Time.deltaTime + self.animTime;
        local rank = Mathf.Lerp(self.selfLastRank, self.nowAnimRank, time/self.selfRankChangeAnimTime);
        --local rank = Mathf.Lerp(50, 10, time/self.selfRankChangeAnimTime);
        if time/self.selfRankChangeAnimTime >= 1 then
            self.selfRankBinder.rankTxt.text=tostring(self.nowRank)
            isOver = true;
            --
            if self.playSpecialAnim  then
                --升到前三名
                self.selfRankBinder.rankAnimation:Play(self.playSpecialAnim)
            end
            if self.selfRankBinder.up_icon.gameObject.activeSelf then
                SoundManager.PlayWithPath(EResType.Audios_storyBgm, "se_bubble_happy", SoundType.UI)
            end

        else
            self.selfRankBinder.rankBg:SetActive(true);
            self.selfRankBinder.rankTxt.text=math.floor(rank);
        end
        if isOver == true then
            --数字跳表完成
            self.selfLastRank=self.nowRank
            self:RefreshMyRank(self.selfLastRank,self.selfRankBinder)
            self.selfRankBinder.up_icon:SetActive(false)
            self.selfRankBinder.down_icon:SetActive(false)

            CommonHelper.SetLocalNewTagState(string.format("AIChangeLastRank_%s",self.playerModel:GetUserID()),self.selfLastRank)
            self.startPlayScoreAnim=false
        end
        self.animTime=time
    end

end

function M:OnRankItemInit(itemGo)
    ---@type RankPlayer
    local itemElem=CommonHelper.GetUIElemBinder(itemGo);
    local item_info={}
    item_info.elemsBinder=itemElem;
    UITools.AddSelfClickHandle(self, itemElem.head, self.OnClickItemInfo, item_info)
    return item_info;
end

---@param data commonGameRankItemV2
function M:OnRankItemUpdate(item_info,data,data_idx)
    ---@type commonGameRankItemV2
    local selfRank=data;
    local index=data_idx;
    local color_format="<color=#ffffff>%s</color>"
    ---@type RankPlayer
    local elemBinder=item_info.elemsBinder;
    --if elemBinder ==nil then
    --    return
    --end
    if selfRank.rank > 0 then
       elemBinder.frameBg.gameObject:SetActive(selfRank.rank <= 3)
        if selfRank.rank <= 3 then
            elemBinder.specialRankImg.gameObject:SetActive(true);
            elemBinder.rankBg:SetActive(false);
            --self.selfBinderPlayer.rank.text = selfRank.rank;
            elemBinder.specialRankImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityAiChallenge, rankSpecialTag[selfRank.rank]);
            elemBinder.frameBg.sprite=self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityAiChallenge,rankSpecialBg[selfRank.rank]);
            elemBinder.specialRankImg:SetNativeSize();
            color_format="<color=#000000>%s</color>"
        else
            elemBinder.specialRankImg.gameObject:SetActive(false);
            elemBinder.rankBg:SetActive(true);
            color_format="<color=#FFFFFF>%s</color>"
            local rankImageList=elemBinder.rankImges;
            for k,v in pairs(rankImageList) do
                v.gameObject:SetActive(false)
            end
            local rankStr=tostring(selfRank.rank)
            for i = 1, #rankStr do
                rankImageList[i].gameObject:SetActive(true)
                rankImageList[i].sprite=self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityAiChallenge,"ai_num_"..string.sub(rankStr, i, i))
            end
        end
    else--未上榜
        elemBinder.specialRankImg.gameObject:SetActive(false);
        elemBinder.rankBg:SetActive(true);
        elemBinder.rank.text = i18NStr.RANK_UNRANKING;
    end
    elemBinder.scoreTxt.text=string.format(color_format,string.format("%.1f", selfRank.score/10))
    local showNicName=CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,selfRank)
    UIHelper.SetCommNameTagShow(elemBinder.commNameShow,self.uiResLoaderCmptCache,showNicName,selfRank.userTag,EnumDefine.NameTagLayoutType.Left)
    elemBinder.headImg.sprite=UIHelper.LoadCustomHead(selfRank.headId,selfRank.roleId,selfRank.skinId,selfRank.model,self.uiResLoaderCmptCache)
    local playerNameText=CommonHelper.GetUIElemBinder(elemBinder.commNameShow).nameTxt
    local nameTxt=playerNameText.text;
    playerNameText.text=string.format(color_format,nameTxt)
    local frame_id=selfRank.frameId
    elemBinder.frameImg.enabled=false
    CommonHelper.SetAvatarFrame(frame_id,elemBinder.frameImg.transform,nil,Vector3.New(0.63,0.63,0.63))

end

function M:RefreshSelfInfo(rank,score)

    ---@type RankPlayer
    local elemBinder=self.selfRankBinder
    elemBinder.scoreTxt.text=string.format("%.1f", score/10)

    self:RefreshMyRank(self.selfLastRank,elemBinder)
    self.selfRankBinder.shineFX:SetActive(false)
    local user_base_data=self.playerModel:GetHomeUserBaseData(4)
    UIHelper.SetCommNameTagShow(elemBinder.commNameShow,self.uiResLoaderCmptCache,self.playerModel:GetNickName(),user_base_data.userTag,EnumDefine.NameTagLayoutType.Left)
    local frame_id=user_base_data.profileFrameID;
    elemBinder.frameImg.enabled=false
    CommonHelper.SetAvatarFrame(frame_id,elemBinder.frameImg.transform,nil,Vector3.New(0.68,0.68,0.68))


    elemBinder.headImg.sprite=UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID,user_base_data.skinID,user_base_data.model,self.uiResLoaderCmptCache)


    --test
   -- rank =0
    local nowRank=rank

    local playRankAnim=false
    --进榜
    local inRank=nowRank <1000 and nowRank >0
    local lastInRank=self.selfLastRank <1000 and self.selfLastRank >0
    --本次和上次  其中一个在榜 而且排名不一样  都要播动画
    if  (inRank or lastInRank) and nowRank ~=self.selfLastRank then
        playRankAnim=true
    end
    --logError("nowRank:%s  lastRank:%s   playRankAnim:%s",nowRank,self.selfLastRank,playRankAnim)

    if playRankAnim then
        if lastInRank then
            if nowRank <=0 then
                elemBinder.up_icon:SetActive(nowRank>self.selfLastRank)
                elemBinder.down_icon:SetActive(nowRank<self.selfLastRank)
            else
                elemBinder.up_icon:SetActive(nowRank<self.selfLastRank)
                elemBinder.down_icon:SetActive(nowRank>self.selfLastRank)
            end

        else
            --没有上次排名存储信息
            elemBinder.up_icon:SetActive(inRank)
            elemBinder.down_icon:SetActive(false)
        end
    end

    self.startPlayScoreAnim=false
    self.playSpecialAnim=nil
    if playRankAnim then
        self.nowAnimRank=nowRank
        if not lastInRank and inRank then
            --上次没上榜  这次上榜了  就从 大-->小 滚动
            self.selfLastRank=999
        end
        if lastInRank and not inRank then
            --上次上榜  这次没上榜  就从 小-->大 滚动
            self.nowAnimRank=1100
        end
        --1 2 3名称滚动
        if nowRank > 0 and nowRank <= 3 and self.selfLastRank>0 and self.selfLastRank>0 and self.selfLastRank<=3 then
            self.selfRankBinder.specialRankImg.gameObject:SetActive(false);
            self.selfRankBinder.rankBg:SetActive(true);
        end

        --播放数字滚动特效
        self.timerTable:Append(function()
            self.startPlayScoreAnim=true
            self.animTime=0
            self.nowRank=nowRank
            elemBinder.animation:Play("SelfRankObj_Arrow")
            if elemBinder.down_icon.gameObject.activeSelf and nowRank >3 and   self.selfLastRank>0 and self.selfLastRank <=3  then
                --名称从前三名掉下来了
                elemBinder.rankAnimation:Play("Rank_Special_Normal")
                --self.playSpecialAnim="Rank_Special_Normal"
                --elemBinder.specialRankImg.gameObject:SetActive(false);

            end
            if elemBinder.up_icon.gameObject.activeSelf and nowRank>0 and  nowRank <=3 and  self.selfLastRank >3 then
                --self.playSpecialAnim=true
                self.playSpecialAnim="Rank_Normal_Special"
            end
            if elemBinder.up_icon.gameObject.activeSelf then
                SoundManager.Play("ai_start_show_1", SoundType.UI)
            end
            if elemBinder.down_icon.gameObject.activeSelf then
                SoundManager.PlayWithPath(EResType.Audios_storyBgm, "se_bubble_trouble", SoundType.UI)
            end


        end,0.5,1)

        self.timerTable:Append(function()
            self.selfRankBinder.shineFX:SetActive(true)
        end,0.65,1)

    else
        self.nowRank=nowRank
        self.selfLastRank=self.nowRank
        self:RefreshMyRank(self.selfLastRank,self.selfRankBinder)
        self.selfRankBinder.up_icon:SetActive(false)
        self.selfRankBinder.down_icon:SetActive(false)

        CommonHelper.SetLocalNewTagState(string.format("AIChangeLastRank_%s",self.playerModel:GetUserID()),self.selfLastRank);
    end


end
function M:RefreshMyRank(rank,elemBinder)

    if rank <=0 or rank >= 1000 then
        --未上榜
        elemBinder.specialRankImg.gameObject:SetActive(false);
        elemBinder.rankBg:SetActive(true);
        if rank <=0 then
            elemBinder.rankTxt.text = i18NStr.ai_study_challenge_rank_unranked;
        end
        if rank >= 1000 then
            elemBinder.rankTxt.text = "999+";
        end

        return
    end
    if rank <= 3 then
        elemBinder.specialRankImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityAiChallenge, rankSpecialTag[rank]);
        elemBinder.specialRankImg.gameObject:SetActive(true);
        elemBinder.rankBg:SetActive(false);
        elemBinder.specialRankImg:SetNativeSize();

    else
        elemBinder.specialRankImg.gameObject:SetActive(false);
        elemBinder.rankBg:SetActive(true);
        elemBinder.rankTxt.text = tostring(rank);
    end
end

function M:RefreshCurrency()
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.AIChallengeExchangeCoin)
    self.uiElemsBinder.currencyNumTxt.text=FormatUtil.FormatAmout7(currNum)
end

function M:SetIsEmpty(isEmpty)
    if isEmpty then
        self.uiElemsBinder.empty:SetActive(true)
        --self.uiElemsBinder.scrollbarVertical:SetActive(false)
        --self.uiElemsBinder.viewBg:SetActive(false)
        --self.uiElemsBinder.selfPlayer:SetActive(false)
    else
        self.uiElemsBinder.empty:SetActive(false)
        --self.uiElemsBinder.scrollbarVertical:SetActive(true)
        --self.uiElemsBinder.viewBg:SetActive(true)
        --self.uiElemsBinder.selfPlayer:SetActive(true)
    end
end

function M:CheckStatus()
    --检查活动状态
    ---@type AIChallengeActivityInfo
    local aiChallengeData=GameModules.ModelMgr:GetModel(EModelType.AIChallengeModel).ActivityData
    if aiChallengeData ~=nil then
        local serverTime = CommonHelper.GetCurrSrvTime()


        if serverTime< aiChallengeData.startTime then
            self.activityStatus=-1
            return
        end
        --是否还在比赛期
        local isStart=serverTime>=aiChallengeData.startTime  and serverTime <aiChallengeData.endTime
        --print("serverTime"..serverTime.."  startTime:"..aiChallengeData.startTime.."     end time:"..aiChallengeData.endTime.."   receiveEndTime:"..aiChallengeData.receiveEndTime)
        if isStart then
            --正常逻辑
            self.activityStatus=0
            if not self.uiElemsBinder.remainTimeTxt.transform.parent.gameObject.activeSelf then
                self.uiElemsBinder.remainTimeTxt.transform.parent.gameObject:SetActive(true)
            end
        else
            local isReceiveTime=serverTime<=aiChallengeData.receiveEndTime
            if isReceiveTime then
                if self.uiElemsBinder.remainTimeTxt.transform.parent.gameObject.activeSelf then
                    self.uiElemsBinder.remainTimeTxt.transform.parent.gameObject:SetActive(false)
                end
                --不能进入战斗
                self.activityStatus=1
            else
                --关闭活动界面
                self.activityStatus=2
                self:OnClickClose()
                UIHelper.HideView(UIViewDef.ActivityAIChallengeExchangeShop)
                UIHelper.HideView(UIViewDef.CommonConfirmWithTodayNotTips)
                UIHelper.HideView(UIViewDef.ActivityAIChallengePersonData)
                CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
                --CommonHelper.ShowTips(i18NStr.ai_study_challenge_toast3)
            end
        end

    end
end



-------------------事件-------------------------------------

function M:OnClickClose()
    self:Close();
end
function M:OnClickCurrencyBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.AIChallengeExchangeCoin], pos)
end

function M:OnRuleTipsClick()
    CommonHelper.GameFlowLog("activity_aichallenge_rules")
    local connectData={
        [1] = {titleStr = "ai_study_challenge_rule_subtitle_1",contentStr = "ai_study_challenge_rule_text_1"},
        [2] = {titleStr = "ai_study_challenge_rule_subtitle_2",contentStr = "ai_study_challenge_rule_text_2"},
        [3] = {titleStr = "ai_study_challenge_rule_subtitle_3",contentStr = "ai_study_challenge_rule_text_3"},
        [4] = {titleStr = "ai_study_challenge_rule_subtitle_4",contentStr = "ai_study_challenge_rule_text_4"},
        [5] = {titleStr = "ai_study_challenge_rule_subtitle_5",contentStr = "ai_study_challenge_rule_text_5"},

    }
    UIHelper.ShowView(UIViewDef.CommSingleRule,connectData,"ai_study_challenge_rule_title")
end


function M:OnRuleTipsClick2()
    CommonHelper.GameFlowLog("activity_aichallenge_rules")
    local connectData={
        [1] = {titleStr = "ai_study_challenge_rank_subtitle_2",contentStr = "ai_study_challenge_rank_text_2"},
        [2] = {titleStr = "ai_study_challenge_rank_subtitle_3",contentStr = "ai_study_challenge_rank_text_3"},
    }
    UIHelper.ShowView(UIViewDef.CommSingleRule,connectData,"ai_study_challenge_rank_subtitle_1")
end


function M:OnClickItemInfo(go,item_info)
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
    if item_info.data.userID == userID then
        --return;
    end
    CommonHelper.GameFlowLog("activity_aichallenge_rank")
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,4,nil,self.rankUseIds);
end
function M:OnClickSelfHead()
    CommonHelper.GameFlowLog("activity_aichallenge_rank")
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
    UIHelper.ShowView(UIViewDef.PersonalPopup, userID,4);
end

function M:OnGameClick()

    CommonHelper.GameFlowLog("activity_aichallenge_play")

    --先判断是否在参赛期
    if self.activityStatus == 1 or self.activityStatus == 2 or self.activityStatus == -1 then
        CommonHelper.ShowTips(i18NStr.ai_study_challenge_toast3)
         return
    end

    --判断白名单
    if self.aiChallengeModel.ActivityData.canGame then
        if self:ShowViewTipPanel() then
            return
        end
        self:GoBattle()
        return
    end
    --判断挑战次数
    if self.remainTimes <= 0 then
        CommonHelper.ShowTips(DateUtil.TransLocalTimeByStr(i18NStr.ai_study_challenge_toast2))
        CommonHelper.GameFlowLog("activity_aichallenge_play_toast_2")
        return
    end

      --判断段位是否满足

    local stageLevel= self.playerModel:GetHomeUserBaseData(4).stageLevel
    local threeStageL=self.playerModel:GetHomeUserBaseData(3).stageLevel
    if  threeStageL >stageLevel then
        stageLevel=threeStageL
    end

    local minStageLevel=self.minStageLevel ==nil or 17
    if stageLevel<minStageLevel  then
        CommonHelper.ShowTips(i18NStr.ai_study_challenge_toast1)
        CommonHelper.GameFlowLog("activity_aichallenge_play_toast_1")
        return
    end


    --判断弹窗
    if self:ShowViewTipPanel() then
        return
    end
    self:GoBattle()

end
function M:ShowViewTipPanel()
    local s_date=os.date("*t",  os.time())

    local todayYMD={year = s_date.year,month = s_date.month,day = s_date.day}
    local todayLocalKey="AiChallengeActivity_"..DateUtil.FormatDate(todayYMD)
    local tipsMask= CommonHelper.GetLocalNewTagShow(todayLocalKey,1)
    if tipsMask then
        --打开提示框
        CommonHelper.ShowMessageBoxWithTodayNotTips(nil,i18NStr.ai_study_challenge_tips_text,nil,todayLocalKey,self.GoBattle)
        return true
    end
    return false
end

function M:GoBattle()
    Event.Brocast(NetEvt.startMortalAIGame)
   local matchModel=GameModules.ModelMgr:GetModel(EModelType.Match)
    local aiChallengeModel=GameModules.ModelMgr:GetModel(EModelType.AIChallengeModel)
    matchModel:startMortalAIGame(aiChallengeModel.ActivityData.activityId);
end

function M:OnPersonClick()
    self.aiChallengeModel:userAIGameDetailStats()
    CommonHelper.GameFlowLog("activity_aichallenge_stats")
end

function M:OnExchangeShopClick()
    CommonHelper.GameFlowLog("activity_aichallenge_shop_click")
    UIHelper.ShowView(UIViewDef.ActivityAIChallengeExchangeShop)
    self.uiElemsBinder.redpoint:SetActive(false)
end

---@param data AIChallengeActivityInfo
function M:aiChallengeActivityInfo(data,req_data)
    --活动数据返回
    --data.endTime= CommonHelper.GetCurrSrvTime()+10
    --data.receiveEndTime= CommonHelper.GetCurrSrvTime()+20
    self.minStageLevel=data.stageLevelLimit
    self.dailyGameLimit=data.dailyGameLimit
    --刷新挑战次数
    self.remainTimes=data.dailyGameLimit -data.dailyGameCount
    self.uiElemsBinder.redpoint:SetActive(data.redPointExchange)
    self.uiElemsBinder.remainTimeTxt.text=string.format(i18NStr["ai_study_challenge_chance"],self.remainTimes)
    --刷新货币数量
    self:RefreshCurrency()


end

---@param data AIChallengeRankAllInfo
function M:OnRankResp(data)
    self.rankUseIds={}
    for k,v in pairs(data.rankList) do
        table.insert(self.rankUseIds,v.userID)
    end
    --刷新排行榜
    self.lisView:UpdateListData(data.rankList,true)
    --刷新自身排名显示
    self:RefreshSelfInfo(data.rank,data.score)
    if #data.rankList > 0 then
        self:SetIsEmpty(false)
    else
        self:SetIsEmpty(true)
    end

end

---@param data userAIGameDetailStatsInfo
function M:OnAiGameDetailResp(data)
    --打开个人对战数据面板
    UIHelper.ShowView(UIViewDef.ActivityAIChallengePersonData,data)
end


return M
