--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/8 10:45:59
    Comment: 
]]
local UIToggleComp = require "UIView/Common/UIToggleComp"
local TimerTable = require "Common/TimerTable"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local DropDownListComp = require "UIView/Common/DropDownListComp"

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local TabType = {
    PreRace = 0,
    MatchRace = 1
}

local MatchBtnStateType = {}
MatchBtnStateType.State1 = 1    --预赛不可匹配
MatchBtnStateType.State2 = 2    --未获得资格
MatchBtnStateType.State3 = 3    --开始匹配
MatchBtnStateType.State4 = 4    --预赛匹配中/取消匹配
MatchBtnStateType.State5 = 5    --预赛结束
MatchBtnStateType.State6 = 6    --决赛资格未决出
MatchBtnStateType.State7 = 7    --决赛未晋级
MatchBtnStateType.State8 = 8    --决赛结束
MatchBtnStateType.State9 = 9    --有资格的玩家，决赛开始后（等待开始，第x轮 00：00）
MatchBtnStateType.State10 = 10  --决赛开始后提前打完了第五场，这时候显示等待比赛结束


local idx_to_mounth =
{
    [1] = 10,
    [2] = 11,
    [3] = 12,
    [4] = 1,
    [5] = 2,
    [6] = 3,
    [7] = 4,
    [8] = 5,
    [9] = 6,
}

local mounth_to_idx =
{
    [10] = 1,
    [11] = 2,
    [12] = 3,
    [1] = 4,
    [2] = 5,
    [3] = 6,
    [4] = 7,
    [5] = 8,
    [6] = 9,
}

local EnglishMonth = {
    [1] = "Jan.",
    [2] = "Feb.",
    [3] = "Mar.",
    [4] = "Apr.",
    [5] = "May",
    [6] = "June",
    [7] = "July",
    [8] = "Aug.",
    [9] = "Sept.",
    [10] = "Oct.",
    [11] = "Nov.",
    [12] = "Dec.",
}

function M:ctor()
end

--StarActivityMainMeetingPanel
function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.tabs = MultiToggleComp.new(uiElemsBinder.tabList, 1, nil, self.OnTabChange, self)
    self.navDropdowns = DropDownListComp.new(uiElemsBinder.navItem, 1, nil, self.OnNavSelect, self, _)
    local names = self:GetTabNames()
    self.navDropdowns:UpdateNames(names)
    self.curSelectTab = nil
    self.selectMounth = nil
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)

    ---@type TeamMatchPageData
    self.curTeamMatchPageData = nil
    self.rankItemLsitData = {}
    self.rankItemLsitBinder = {}
    for i,v in pairs(self.uiElemsBinder.rankItemList) do
        self.rankItemLsitBinder[i] = CommonHelper.GetUIElemBinder(v)
    end
end

function M:OnShow(returnParam)
    self.timerTable = TimerTable.new()
    self.timerTable2 = TimerTable.new()
    self.timerTable3 = TimerTable.new()
    self.curSelectTab = TabType.PreRace
    self.returnParam = returnParam
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    if self.returnParam and self.curTeamMatchPageData then
        self.starActivityModel:teamMatchPage(self.curTeamMatchPageData.stage,self.curTeamMatchPageData.month)
    else
        self.starActivityModel:teamMatchPage(-1)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHomeBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.matchButton, self.OnClickMatchBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.matchInfoButton, self.OnClickMatchBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.matchInfoCloseButton, self.OnClickMatchInfoCloseButton)

    UITools.AddSelfClickHandle(self, uiElemsBinder.rankingButton, self.OnClickRankBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.watchButton, self.OnClickWatchBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.brandButton, self.OnClickPaipuBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rewardBtn, self.OnClickRewardBtn)

    Event.AddSelfListener(self, NetEvt.teamMatchPage, self.OnTeamMatchPage)
    Event.AddSelfListener(self, NetEvt.startTeamMatch, self.RefershMatchBtnShow)
    Event.AddSelfListener(self, NetEvt.cancelTeamMatch, self.RefershMatchBtnShow)
    Event.AddSelfListener(self, NetEvt.teamMatchCount, self.RefershMatchMember)
    Event.AddSelfListener(self, InternalEvt.starActivityMainMeetingPlayAnimator, self.OnPlayEnterAnimator)
    for index,binder in pairs(self.rankItemLsitBinder) do
        UITools.AddSelfClickHandleSafe(self, binder.headGo, self.OnClickRankListItemHead,index)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickRankListItemHead(go,index)
    ---@type EXTeamRankItemData
    local data = self.rankItemLsitData[index]
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID)
end

function M:OnTeamMatchPage(data)
    self:RefershPanel()
end

function M:RefershPanel()
    --刷新左边Tab锁住状态
    self:RefershTabState()
    --刷新下方的分数和排名信息
    self:RefershRankShow()
    --刷新匹配按钮的状态
    self:RefershMatchBtnShow()
    --检测弹窗
    self.starActivityModel:CheckMainPopWindow()
    --检测牌谱和观战回调打开界面
    self:CheckReturnOpen()
end

function M:CheckReturnOpen()
    if self.returnParam then
        UIHelper.ShowView(UIViewDef.StarActivityMainDetail,self.returnParam)
        self.returnParam = nil
    end
end

function M:RefershTabState()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    self.selectMounth = self.curTeamMatchPageData.month
    if self.curTeamMatchPageData.stage == 0 then
        self.curSelectTab = TabType.PreRace
    elseif self.curTeamMatchPageData.stage == 1 then
        self.curSelectTab = TabType.MatchRace
    end
    self.tabs:SetSelect(self.curSelectTab + 1)
    self.uiElemsBinder.mainRaceText.text = string.format("%s",DateUtil.FormatServerTime7(self.curTeamMatchPageData.finalStartAt))
    self.uiElemsBinder.preRaceText.text = string.format("%s",DateUtil.FormatServerTime7(self.curTeamMatchPageData.preStartAt))

    if self.curTeamMatchPageData.maxOpenMonth then
        local names = self:GetTabNames(self.curTeamMatchPageData.maxOpenMonth)
        self.navDropdowns:UpdateNames(names)
        self.navDropdowns:UpdateItemNum(#names)
    end
    self.navDropdowns:SetSelect(mounth_to_idx[self.curTeamMatchPageData.month])
end

function M:RefershRankShow()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    --蛇皮需求，还有可能玩家没打完但是客户端根据时间判断已经结束的情况，只能根据是否有排行榜数据来控制显示了
    if self.curTeamMatchPageData.ranks[1] then
        self.uiElemsBinder.scoreRankingShow:SetActive(false)
        self.uiElemsBinder.rankShow:SetActive(true)
        self:SetMainRankItem(self.curTeamMatchPageData.ranks[1],self.curTeamMatchPageData.ranks[2],self.curTeamMatchPageData.ranks[3])
        return
    else
        if self.curTeamMatchPageData.canMatch then
            self.uiElemsBinder.rankShow:SetActive(false)
            self.uiElemsBinder.scoreRankingShow:SetActive(true)
            self.uiElemsBinder.curSourceText.text = self.curTeamMatchPageData.value / 10
            if self.curTeamMatchPageData.rank <= 0 then
                self.uiElemsBinder.curRankText.text = i18NStr.RANK_UNRANKING
            else
                self.uiElemsBinder.curRankText.text = self.curTeamMatchPageData.rank
            end
        else
            self.uiElemsBinder.rankShow:SetActive(false)
            self.uiElemsBinder.scoreRankingShow:SetActive(false)
        end
    end
end

function M:OnUpdateMemberTimer()
    self.starActivityModel:teamMatchCount(self.curTeamMatchPageData.classifyId)
end

function M:RefershMatchMember(count)
    self.uiElemsBinder.numberText.text = count
end

function M:RefershMatchBtnShow()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()

    --刷新按钮之前要计时刷新当前匹配人数
    if self.timerTable3 then
        self.timerTable3:Clear()
    end
    self.timerTable3:Append(self.OnUpdateMemberTimer, 20, -1, self, true,true)
    local serverTime = CommonHelper.GetCurrSrvTime()
    --预赛时
    if self.curSelectTab == TabType.PreRace then
        self.uiElemsBinder.btnUpText.text = string.format(i18NStr.FLKZ_DUEL_TIME_FIRST,DateUtil.FormatServerTimeHM(self.curTeamMatchPageData.preStartAt),DateUtil.FormatServerTimeHM(self.curTeamMatchPageData.preEndAt))
        --状态5：预赛匹配结束
        if serverTime >= self.curTeamMatchPageData.preEndAt then
            self:SetMatchBtnState(MatchBtnStateType.State5)
            return
        end
        --状态2：预赛匹配但是未获得资格
        if not self.curTeamMatchPageData.canMatch then
            if self.curTeamMatchPageData.isPreAuth then
                self:SetMatchBtnState(MatchBtnStateType.State2)
            else
                self:SetMatchBtnState(MatchBtnStateType.State6)
            end
            return
        end
        --状态1：预赛不可匹配，当前时间未到预赛开始时间
        if serverTime < self.curTeamMatchPageData.preStartAt then
            self:SetMatchBtnState(MatchBtnStateType.State1)
            return
        end
        --状态3：预赛可匹配
        if not self.curTeamMatchPageData.isMatching then
            self:SetMatchBtnState(MatchBtnStateType.State3)
            return
        end
        --状态4：预赛可匹配
        if self.curTeamMatchPageData.isMatching then
            self:SetMatchBtnState(MatchBtnStateType.State4)
            return
        end
    --决赛时
    elseif self.curSelectTab == TabType.MatchRace then
        self.uiElemsBinder.btnUpText.text = string.format(i18NStr.FLKZ_DUEL_TIME_FINAL,DateUtil.FormatServerTimeHM(self.curTeamMatchPageData.finalStartAt),DateUtil.FormatServerTimeHM(self.curTeamMatchPageData.finalEndAt))

        --其实没有到决赛开始时间，但是预赛后端已经打完了，这个时候忽略finalStartAt判断
        --状态6：决赛不可匹配，当前时间未到预赛开始时间
        if not self.curTeamMatchPageData.isPreEnd and serverTime < self.curTeamMatchPageData.finalStartAt then
            self:SetMatchBtnState(MatchBtnStateType.State6)
            return
        end

        --状态8：决赛匹配结束
        if serverTime >= self.curTeamMatchPageData.finalEndAt then
            self:SetMatchBtnState(MatchBtnStateType.State8)
            return
        end
        --状态7：决赛匹配但是未获得资格
        if not self.curTeamMatchPageData.canMatch then
            self:SetMatchBtnState(MatchBtnStateType.State7)
            return
        end
        --状态10：决赛开始后提前打完了第五场，这时候显示等待比赛结束
        if self.curTeamMatchPageData.round == 0 and serverTime < self.curTeamMatchPageData.finalEndAt then
            self:SetMatchBtnState(MatchBtnStateType.State10)
            return
        end
        --状态9：决赛匹配中
        self:SetMatchBtnState(MatchBtnStateType.State9)
        return
    end
end

function M:SetMatchBtnState(state)
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    self.matchBtnState = state
    if state <= MatchBtnStateType.State4 then
        self.uiElemsBinder.matchInfoButton:SetActive(false)
        self.uiElemsBinder.matchButton:SetActive(true)
        self.uiElemsBinder.matchInfoCloseButton:SetActive(false)
    else
        self.uiElemsBinder.matchInfoButton:SetActive(true)
        self.uiElemsBinder.matchButton:SetActive(false)
        self.uiElemsBinder.matchInfoSmallText.gameObject:SetActive(false)
    end
    if self.timerTable then
        self.timerTable:Stop()
        self.timerTable:Clear()
    end
    self.uiElemsBinder.numberText.text = self.curTeamMatchPageData.matchCount
    if state == MatchBtnStateType.State1 then
        self.uiElemsBinder.matchButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_1")
        self.uiElemsBinder.matchBtnText.text = i18NStr.FLKZ_DUEL_MATCH

    elseif state == MatchBtnStateType.State2 then
        self.uiElemsBinder.matchButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_1")
        self.uiElemsBinder.matchBtnText.text = i18NStr.FLKZ_DUEL_MATCH_CANNOT

    elseif state == MatchBtnStateType.State3 then
        self.uiElemsBinder.matchButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_3")
        self.uiElemsBinder.matchBtnText.text = i18NStr.FLKZ_DUEL_MATCH

    elseif state == MatchBtnStateType.State4 then
        self.uiElemsBinder.matchButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_3")
        self.uiElemsBinder.matchInfoCloseButton:SetActive(true)
        self:AppendMatchBtnTimer()
    elseif state == MatchBtnStateType.State5 then
        self.uiElemsBinder.matchInfoButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_0")
        self.uiElemsBinder.matchInfoText.gameObject:SetActive(true)
        self.uiElemsBinder.matchInfoText.text = i18NStr.FLKZ_DUEL_MATCH_END
    elseif state == MatchBtnStateType.State6 then
        self.uiElemsBinder.matchInfoButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_0")
        self.uiElemsBinder.matchInfoText.gameObject:SetActive(true)
        self.uiElemsBinder.matchInfoText.text = i18NStr.FLKZ_DUEL_MATCH_NOT_END
    elseif state == MatchBtnStateType.State7 then
        self.uiElemsBinder.matchInfoButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_0")
        self.uiElemsBinder.matchInfoText.gameObject:SetActive(true)
        self.uiElemsBinder.matchInfoText.text = i18NStr.FLKZ_DUEL_MATCH_NOT_ADVANCE
    elseif state == MatchBtnStateType.State8 then
        self.uiElemsBinder.matchInfoButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_0")
        self.uiElemsBinder.matchInfoText.gameObject:SetActive(true)
        self.uiElemsBinder.matchInfoText.text = i18NStr.FLKZ_DUEL_MATCH_END_1
    elseif state == MatchBtnStateType.State9 then
        self.uiElemsBinder.matchInfoButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_2")
        self:AppendFinalMatchBtnTimer()
    elseif state == MatchBtnStateType.State10 then
        self.uiElemsBinder.matchInfoButtonBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "common_btn_0")
        self.uiElemsBinder.matchInfoText.gameObject:SetActive(true)
        self.uiElemsBinder.matchInfoText.text = i18NStr.FLKZ_DUEL_WATING_RESULT
    end
end

function M:OnClickMatchBtn()
    local state = self.matchBtnState
    if state == MatchBtnStateType.State1 then
        CommonHelper.ShowTips(i18NStr.FLKZ_DUEL_ERROR_CORD_1)
    elseif state == MatchBtnStateType.State2 then
        CommonHelper.ShowTips(i18NStr.FLKZ_DUEL_ERROR_CORD_3)
    elseif state == MatchBtnStateType.State3 then
        self.starActivityModel:startTeamMatch(self.curTeamMatchPageData.classifyId)
    elseif state == MatchBtnStateType.State4 then
        self:OnClickMatchInfoCloseButton()
    elseif state == MatchBtnStateType.State5 then
        CommonHelper.ShowTips(i18NStr.FLKZ_DUEL_ERROR_CORD_2)
    elseif state == MatchBtnStateType.State6 then
        CommonHelper.ShowTips(i18NStr.FLKZ_DUEL_ERROR_CORD_4)
    elseif state == MatchBtnStateType.State7 then
        CommonHelper.ShowTips(i18NStr.FLKZ_DUEL_ERROR_CORD_5)
    elseif state == MatchBtnStateType.State8 then
        CommonHelper.ShowTips(i18NStr.FLKZ_DUEL_ERROR_CORD_6)
    elseif state == MatchBtnStateType.State9 then
        return
    elseif state == MatchBtnStateType.State10 then
        return
    end
end

function M:OnClickMatchInfoCloseButton()
    self.starActivityModel:cancelTeamMatch(self.curTeamMatchPageData.classifyId)
end

function M:AppendMatchBtnTimer()
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.timerTable:Append(function()
        local matchExpireTime = self.starActivityModel:GetMatchExpireTime()
        if not matchExpireTime then
            self.timerTable:Clear()
            return
        end
        local serverTime = CommonHelper.GetCurrSrvTime()
        local time = serverTime - matchExpireTime
        self.uiElemsBinder.matchBtnText.text = DateUtil.FormatServerTime5(time)
    end,1,-1,nil,nil,true)
end

function M:AppendFinalMatchBtnTimer()
    self.uiElemsBinder.matchInfoText.gameObject:SetActive(false)
    self.uiElemsBinder.matchInfoSmallText.gameObject:SetActive(true)
    if self.timerTable2 then
        self.timerTable2:Clear()
    end
    self.timerTable2:Append(function()
        ---@type TeamMatchPageData
        self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
        if self.curTeamMatchPageData.nextAt <= 0 then
            self.timerTable2:Clear()
            return
        end
        local serverTime = CommonHelper.GetCurrSrvTime()
        local time = self.curTeamMatchPageData.nextAt - serverTime
        if time <= 0 then
            time = 0
        end
        self.uiElemsBinder.matchInfoSmallText.text = string.format(i18NStr.FLKZ_DUEL_MATCH_WAITING.."\n%s",self.curTeamMatchPageData.round, DateUtil.FormateLeftTime(time))
    end,1,-1,nil,nil,true)
end

function M:GetTabNames(maxOpenMonth)
    local maxIndex = 7
    if maxOpenMonth and maxOpenMonth > 0 then
        maxIndex = mounth_to_idx[maxOpenMonth]
    end
    local names = {}
    for i,v in pairs(idx_to_mounth) do
        if i <= maxIndex then
            if LocalizationUtil.GetLanguage() == LanguageType.English then
                names[i] = EnglishMonth[v]
            else
                names[i] = string.format(i18NStr.FLKZ_DUEL_MONTH_DISPLAY,v)
            end
        end
    end
    return names
end

function M:SetMainRankItem(itemData1,itemData2,itemData3)
    self:UpdateMainRankItem(1,itemData1)
    self:UpdateMainRankItem(2,itemData2)
    self:UpdateMainRankItem(3,itemData3)
end

---@param itemData TeamMatchRankItemData
function M:UpdateMainRankItem(index,itemData)
    local itemBinder = self.rankItemLsitBinder[index]
    self.rankItemLsitData[index] = itemData
    if nil == itemData then
        itemBinder.notText.text = i18NStr.RANK_EMPTY
        itemBinder.headGo:SetActive(false)
        itemBinder.notHeadGo:SetActive(true)
        return
    end
    itemBinder.headGo:SetActive(true)
    itemBinder.notHeadGo:SetActive(false)
    itemBinder.rankValueText.text = itemData.score / 10
    --itemBinder.nameText.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,itemData)
    UIHelper.SetCommNameTagShow(itemBinder.commNameShow,self.uiResLoaderCmptCache,CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,itemData),itemData.userTag,EnumDefine.NameTagLayoutType.Mid)
    itemBinder.headImg.sprite = UIHelper.LoadCustomHead(itemData.headID,itemData.roleID, itemData.skinID,itemData.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(itemData.profileFrameID,itemBinder.frameTrans)
end


function M:OnTabChange(idx, pre_select_idx)
    local uiElemsBinder = self.uiElemsBinder
    if idx == 1 then
        self.curSelectTab = TabType.PreRace
    elseif idx == 2 then
        self.curSelectTab = TabType.MatchRace
    end
    self.starActivityModel:teamMatchPage(self.curSelectTab,self.selectMounth)
end

function M:OnNavSelect(idx, navIdx)
    self.selectMounth = idx_to_mounth[idx]
    self.starActivityModel:teamMatchPage(self.curSelectTab,self.selectMounth)
end

function M:OnClickHomeBtn()
    self.starActivityModel:teamMatchNotify()
    self:Close()
    self.starActivityModel:CloseAllFLHSPanel()
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.StarActivityMeetingRule)
end

function M:OnClickClose()
    if self.navDropdowns:IsSelecting() then
        self.navDropdowns:OnClickEventMask()
        return
    end
    self.starActivityModel:teamMatchNotify()
    self:Close()
end

function M:OnClickRankBtn()
    UIHelper.ShowView(UIViewDef.StarActivityMainDetail,1)
end

function M:OnClickWatchBtn()
    UIHelper.ShowView(UIViewDef.StarActivityMainDetail,2)
end

function M:OnClickPaipuBtn()
    UIHelper.ShowView(UIViewDef.StarActivityMainDetail,3)
end

function M:OnClickRewardBtn()
    UIHelper.ShowView(UIViewDef.StarActivityPre)
end

function M:OnClickDisableTab()
    CommonHelper.ShowTips(i18NStr.FLKZ_DUEL_ERROR_CORD_1)
end

function M:OnClose()
    if self.curTeamMatchPageData then
        self.starActivityModel:cancelTeamMatch(self.curTeamMatchPageData.classifyId)
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.timerTable2 then
        self.timerTable2:Clear()
        self.timerTable2 = nil
    end
    if self.timerTable3 ~= nil then
        self.timerTable3:Clear()
        self.timerTable3 = nil
    end
    local data = self.starActivityModel:GetEXTeamPageData()
    if data and data.matchRed then
        self.starActivityModel:eXTeamPage()
    end
    Event.Brocast(InternalEvt.starActivityMainPlayAnimator)
end

function M:OnPlayEnterAnimator()
    self.uiElemsBinder.animator:Play("StarActivityMainMeetingPanel",0,0)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    if self.tabs then
        local sub_tab_names = {i18NStr.FLKZ_DUEL_MATCH_FIRST, i18NStr.FLKZ_DUEL_MATCH_FINAL}
        self.tabs:UpdateName(sub_tab_names)
    end
    if self.navDropdowns then
        local maxOpenMonth = self.curTeamMatchPageData and self.curTeamMatchPageData.maxOpenMonth
        local names = self:GetTabNames(maxOpenMonth)
        self.navDropdowns:UpdateNames(names)
    end
end

return M
