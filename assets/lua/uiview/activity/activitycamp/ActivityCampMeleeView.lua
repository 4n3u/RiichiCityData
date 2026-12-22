--[[
    %@des
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCampMeleeViewBinder
---@field mainView UnityEngine.GameObject
---@field detialView UnityEngine.GameObject
---@field teamView UnityEngine.GameObject
---@field giftBtn UnityEngine.GameObject
---@field campLayout UnityEngine.RectTransform
---@field text1 UnityEngine.UI.Text
---@field text2 UnityEngine.UI.Text
---@field logoImg UnityEngine.UI.Image
---@field logoName UnityEngine.UI.Text
---@field joinBtn UnityEngine.GameObject
---@field btnText UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type ActivityCampMeleeViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

--------------------------------------------------------------------

---@class TeamBattleInfo
---@field activityInfo TeamBattleActivityInfo 活动信息
---@field selfInfo TeamBattleSelfInfo 个人信息

---@class TeamBattleSelfInfo
---@field teamId number ID
---@field point number 分数
---@field rank number 排名
---@field surpass number 个人排名top%
---@field teamPoint number 队伍分数
---@field teamRank number 队伍排名
---@field teamLeaderNickname string 队长昵称

---@class TeamBattleActivityInfo
---@field activityId number 活动ID
---@field startTime number 活动开始时间
---@field endTime number 活动结束时间
---@field battleStartTime number 对战统计开始时间
---@field battleEndTime number 对战统计结束时间
---@field awardTime number 奖励开始发放时间
---@field teamRankAwardsConfig TeamBattleTeamRankAwardsConfig[] 队伍排名奖励
---@field roleRankAwardsConfig TeamBattleRoleRankAwardsConfig[] 个人排名奖励
---@field teamConfig TeamBattleTeamConfig[]  队伍配置

---@class TeamBattleAward
---@field itemId number 物品id
---@field itemNum number 物品数量

---@class TeamBattleTeamRankAwardsConfig
---@field rank number 排名
---@field awards TeamBattleAward[] 奖励

---@class TeamBattleRoleRankAwardsConfig
---@field minRank number 获取奖励最小排名
---@field maxRank number 获取奖励最大排名
---@field surpass number 获取奖励的top%
---@field awards TeamBattleAward[] 奖励

---@class TeamBattleTeamConfig
---@field id number id
---@field joinAward TeamBattleAward 加入队伍奖励

---@class TeamBattleTeamRankInfo
---@field rank TeamBattleTeamRankEntity[] 排名
---@field selfInfo TeamBattleTeamRankSelfEntity 个人信息

---@class TeamBattleTeamRankEntity
---@field rank number 排名
---@field teamId number 队伍ID
---@field point number 分数
---@field leaderId number 队长id
---@field nickName number 队长昵称
---@field roleId number 队长使用角色
---@field frameId number 队长使用头像框

---@class TeamBattleTeamRankSelfEntity
---@field teamId number 队伍ID

---@class TeamBattleUserRankInfo
---@field rank TeamBattleUserRankEntity[] 排名
---@field selfInfo TeamBattleUserRankSelfEntity 个人信息

---@class TeamBattleUserRankEntity
---@field rank number 排名
---@field userID number 玩家id
---@field point number 分数
---@field nickName number 昵称
---@field roleId number 使用角色
---@field frameId number 使用头像框
---@field titleId number 使用称号

---@class TeamBattleUserRankSelfEntity
---@field point number 分数
---@field rank number 排名
---@field surpass number 个人排名top%
---@field nickName number 昵称
---@field roleId number 使用角色
---@field frameId number 使用头像框
---@field titleId number 使用称号

---@class teamBattleQuizInfo
---@field quizId number
---@field matchClassifyId string
---@field teams teamBattleQuizTeam[]
---@field quizStartAt number
---@field quizEndAt number
---@field status number
---@field userQuizTeam number

---@class teamBattleQuizTeam
---@field teamId number
---@field userId number
---@field nickName string
---@field roleId number
---@field frameId number
---@field titleId number
---@field skinId number
---@field model number
---@field headId number
---@field isWin boolean
---@field quizPercent number

---@class teamBattleUserQuizRspInfo
---@field teamId number
---@field percent number

--- END ------------------------------------------------------------
function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type TeamBattleActivityInfo
    self.activityData = {}
    ---@type TeamBattleSelfInfo
    self.teamBattleSelfInfo = {}
    self.campBinnerList = {}
    for index,itemGo in pairs(uiElemsBinder.itemList) do
        local binder = CommonHelper.GetUIElemBinder(itemGo)
        UITools.AddSelfClickHandle(self, binder.itemGo, self.OnClickImg, index)
        table.insert(self.campBinnerList,binder)
    end
    self.activityCampMeleeSinglBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.activityCampMeleeSingle)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.curSelectIndex = 0
    self.activityModel:teamBattleInfo()
    CommonHelper.GameFlowLog("activity_camp_confrontation_click", 1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.joinBtn, self.OnClickJoinBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.giftBtn, self.OnClickGiftBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)

    UITools.AddSelfClickHandle(self, self.activityCampMeleeSinglBinder.right, self.OnClickRight)
    UITools.AddSelfClickHandle(self, self.activityCampMeleeSinglBinder.left, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, self.activityCampMeleeSinglBinder.join, self.OnClickJoinBtn)
    UITools.AddSelfClickHandle(self, self.activityCampMeleeSinglBinder.back, self.OnClickBack)
    UITools.AddSelfClickHandle(self, self.activityCampMeleeSinglBinder.cardBack.gameObject, self.OnClickItem)



    Event.AddSelfListener(self, NetEvt.teamBattleInfo, self.RefershView)
    Event.AddSelfListener(self, NetEvt.teamBattleJoin, self.ToRefershView)
end

function M:OnClickItem(go)
    local pos = go.transform.position
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 32005}, pos)
end

function M:OnClickRight()
    local count = #self.activityCampMeleeSinglBinder.roleList;
    self.curSelectIndex = self.curSelectIndex + 1
    if self.curSelectIndex > count then
        self.curSelectIndex = count
    end
    self:ShowCampInfoView();
    self.activityCampMeleeSinglBinder.animation:Play("ActivityCampMeleeSingle_Into",0,0);
end

function M:OnClickLeft()
    self.curSelectIndex = self.curSelectIndex - 1
    if self.curSelectIndex <=0 then
        self.curSelectIndex = 1
    end
    self:ShowCampInfoView();
    self.activityCampMeleeSinglBinder.animation:Play("ActivityCampMeleeSingle_Into",0,0);
end

function M:OnClickBack()
    self:HideCampInfoView();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:ToRefershView()
    self.activityModel:teamBattleInfo()
end

function M:RefershView()
    local teamBattleInfo = self.activityModel:GetTeamBattleInfoData()
    self.activityData = teamBattleInfo.activityInfo
    self.teamBattleSelfInfo = teamBattleInfo.selfInfo
    if self.teamBattleSelfInfo.teamId > 0 then
        self:RefershCampMeleeDetialView()
    else
        self:RefershCampMeleeList()
    end
end

function M:OnClickJoinBtn()
    local conent = string.format(i18NStr.ACTIVITY_RIVALRY_ADD_TIPS_3,i18NStr["TEAM_NAME_"..self.curSelectIndex])
    CommonHelper.ShowConfirm(conent, function()
        CommonHelper.GameFlowLog("activity_camp_confrontation_join_click", self.curSelectIndex)
        self.activityModel:teamBattleJoin(self.curSelectIndex)
    end)
end

function M:OnClickGiftBtn()
    UIHelper.ShowView(UIViewDef.ActivityCampMeleeReward)
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.ActivityCampMeleeRule)
end

function M:OnClickImg(go,index)
    self.curSelectIndex = index
    self:ShowCampInfoView(true);
    --self:RefershCampMeleeList()
end

function M:ShowCampInfoView(first)
    if first then
        self.activityCampMeleeSinglBinder.normal:SetActive(false)
    else
        self.activityCampMeleeSinglBinder.normal:SetActive(true)
    end
    self.uiElemsBinder.activityCampMeleeSingle:SetActive(true)
    --self.activityCampMeleeSinglBinder.cardBack.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CampMelee", "center_icon_"..self.curSelectIndex)
    self.activityCampMeleeSinglBinder.teamName.text = i18NStr["TEAM_NAME_"..self.curSelectIndex];
    self.activityCampMeleeSinglBinder.roleName.text = i18NStr["TEAM_INTRODUCE_"..self.curSelectIndex.."_1"];
    local count = #self.activityCampMeleeSinglBinder.roleList;
    for i=1,count do
        self.activityCampMeleeSinglBinder.roleList[i]:SetActive(i == self.curSelectIndex)
        self.activityCampMeleeSinglBinder.smalLogos[i]:SetActive(i == self.curSelectIndex)
        self.activityCampMeleeSinglBinder.normalLogos[i]:SetActive(i == self.curSelectIndex)
    end
    if self.curSelectIndex <=1 then
        self.activityCampMeleeSinglBinder.left:SetActive(false)
        self.activityCampMeleeSinglBinder.right:SetActive(true)
    elseif self.curSelectIndex >= count then
        self.activityCampMeleeSinglBinder.left:SetActive(true)
        self.activityCampMeleeSinglBinder.right:SetActive(false)
    else
        self.activityCampMeleeSinglBinder.left:SetActive(true)
        self.activityCampMeleeSinglBinder.right:SetActive(true)
    end
end

function M:HideCampInfoView()
    self.uiElemsBinder.activityCampMeleeSingle:SetActive(false)
end

function M:RefershCampMeleeList()
    self.uiElemsBinder.mainView:SetActive(true)
    self.uiElemsBinder.detialView:SetActive(false)
    for i,binder in pairs(self.campBinnerList) do
        --binder.selectImg:SetActive(self.curSelectIndex == i)
    end
    if self.curSelectIndex and self.curSelectIndex > 0 then
        self.uiElemsBinder.notSelectTextLayout:SetActive(false)
        self.uiElemsBinder.selectTextLayout:SetActive(true)
        self.uiElemsBinder.joinBtn:SetActive(true)
        self.uiElemsBinder.text1.text = i18NStr["TEAM_INTRODUCE_"..self.curSelectIndex]
        self.uiElemsBinder.text2.text = i18NStr["TEAM_INTRODUCE_"..self.curSelectIndex.."_1"]
    else
        self.uiElemsBinder.notSelectTextLayout:SetActive(true)
        self.uiElemsBinder.selectTextLayout:SetActive(false)
        self.uiElemsBinder.joinBtn:SetActive(false)
    end
end

function M:RefershCampMeleeDetialView()
    self.uiElemsBinder.mainView:SetActive(false)
    self.uiElemsBinder.activityCampMeleeSingle:SetActive(false)
    self.uiElemsBinder.detialView:SetActive(true)
    local count = #self.uiElemsBinder.roleList
    for i = 1, count do
        self.uiElemsBinder.roleList[i]:SetActive(i==self.teamBattleSelfInfo.teamId)
        self.uiElemsBinder.normalLogos[i]:SetActive(i==self.teamBattleSelfInfo.teamId)
        self.uiElemsBinder.smalLogos[i]:SetActive(i==self.teamBattleSelfInfo.teamId)
    end
    --self.uiElemsBinder.logoImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CampMeleeDetail", "center_img_logo_"..self.teamBattleSelfInfo.teamId)
    self.uiElemsBinder.infoNameList[1].text = i18NStr["TEAM_INTRODUCE_"..self.teamBattleSelfInfo.teamId.."_1"];
    self.uiElemsBinder.infoNameList[2].text = FormatUtil.FormatAmout7(self.teamBattleSelfInfo.teamPoint) .. " PT"
    self.uiElemsBinder.infoNameList[3].text = self.teamBattleSelfInfo.teamRank
    self.uiElemsBinder.infoNameList[4].text = self.teamBattleSelfInfo.point .. " PT"
    local selfRankStr
    if self.teamBattleSelfInfo.rank == 0 then
        selfRankStr = i18NStr.RANK_UNRANKING
    elseif self.teamBattleSelfInfo.rank > 100 then
        selfRankStr = string.format(i18NStr.ACTIVITY_RIVALRY_REWARD_RANK_2,self.teamBattleSelfInfo.surpass)
    else
        selfRankStr = self.teamBattleSelfInfo.rank
    end
    self.uiElemsBinder.infoNameList[5].text = selfRankStr
    self.uiElemsBinder.logoName.text = i18NStr["TEAM_NAME_"..self.teamBattleSelfInfo.teamId]
   -- self.uiElemsBinder.logoImg:SetNativeSize()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.activityCampMeleeSinglBinder)
end


return M
