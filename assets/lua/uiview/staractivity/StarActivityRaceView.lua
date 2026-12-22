--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/12 12:19:28
    Comment:
]]
local UIListView = require "UIView/Common/UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local idx_to_mounth =
{
    [1] = 9,
    [2] = 10,
    [3] = 11,
    [4] = 12,
    [5] = 1,
    [6] = 2,
    [7] = 3,
    [8] = 4,
    [9] = 5,
    [10] = -1,
}

local idx_to_mounthStr =
{
    [1] = 202409,
    [2] = 202410,
    [3] = 202411,
    [4] = 202412,
    [5] = 202501,
    [6] = 202502,
    [7] = 202503,
    [8] = 202504,
    [9] = 202505,
    [10] = -1,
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

local teamId_to_color =
{
    [1] = "#72C53B",
    [2] = "#E84B84",
    [3] = "#F05739",
    [4] = "#C59439",
    [5] = "#F96F24",
    [6] = "#EFC226",
    [7] = "#9CBFD1",
    [8] = "#4672FF",
}

local MatchPreStateType = {}
MatchPreStateType.State1 = 1    --可预测
MatchPreStateType.State2 = 2    --预测后未出结果
MatchPreStateType.State3 = 3    --预测出结果（对）
MatchPreStateType.State4 = 4    --预测出结果（错）
MatchPreStateType.State5 = 5    --预测未开始
MatchPreStateType.State6 = 6    --预测过期

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    ---@type ExTeamGuessPageData
    self.exTeamGuessPageData = nil
    ---@type ExTeamUserGuessPageData
    self.exTeamUserGuessPageData = nil
    ---@type table<number,userdata> raceId,UIelemsBinder
    self.raceUIelemsBinderMap = {}
    self.isSelf = false
    self.tabs = MultiToggleComp.new(self.uiElemsBinder.tabList, 1, nil, self.OnTabChange, self)
    self.rank_list_view = UIListView.new(self.uiElemsBinder.listView, self.OnInitRaceItem, self.OnUpdateRaceItem, self)
    self.timerTables = {}
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.expBtn, self.OnClickExpBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHomeBtn)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.exTeamGuessPage, self.RefershView)
    Event.AddSelfListener(self, NetEvt.exTeamGuess, self.RefershView)
    Event.AddSelfListener(self, NetEvt.exTeamUserGuessPage, self.RefershView)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.curSelectTab = 1
    --local serverTime = CommonHelper.GetCurrSrvTime()
    --local date = DateUtil.FormatUnixTime2Date(serverTime)
    --local timeStr = date.year..date.month

    self.starActivityModel:exTeamGuessPage()
end

function M:RefershView()
    self.exTeamGuessPageData = self.starActivityModel:GetExTeamGuessPageData()
    self.exTeamUserGuessPageData = self.starActivityModel:GetExTeamUserGuessPageData()
    --货币刷新
    self:OnExpNumChange()
    --刷新下面预测
    self:RefershResultShow()
end

function M:SetelctCurTab(monthStr)
    for i,v in pairs(idx_to_mounthStr)do
        if tostring(v) == monthStr then
            self.curSelectTab = i
            self.tabs:SetSelect(self.curSelectTab)
            break
        end
    end
end

function M:RefershResultShow()
    self.uiElemsBinder.myPreGo:SetActive(self.isSelf)
    self.uiElemsBinder.rankScoreGo:SetActive(not self.isSelf)
    self:ClearAllTimer()
    if self.isSelf then
        self.uiElemsBinder.totalPreTimes.text = self.exTeamUserGuessPageData.guessCount
        self.uiElemsBinder.preSuccessText.text = self.exTeamUserGuessPageData.winCount
        self.uiElemsBinder.totleGetText.text = self.exTeamUserGuessPageData.winItemCount
        if self.exTeamUserGuessPageData and #self.exTeamUserGuessPageData.games > 0 then
            self.uiElemsBinder.rankListGo:SetActive(true)
            self.uiElemsBinder.emptyNode:SetActive(false)
            self:RefershListAnimatorStart()
            self.rank_list_view:UpdateListData(self.exTeamUserGuessPageData.games)
        else
            self.uiElemsBinder.rankListGo:SetActive(false)
            self.uiElemsBinder.emptyNode:SetActive(true)
        end
    else
        self:SetelctCurTab(self.exTeamGuessPageData.month)
        self.uiElemsBinder.flhsTotalRankText.text = self.exTeamGuessPageData.rank
        self.uiElemsBinder.flhsTotalScoreText.text = self.exTeamGuessPageData.point / 10
        self.uiElemsBinder.flhsFirstDeText.text = self.exTeamGuessPageData.topDistance / 10
        self.uiElemsBinder.flhsRaceText.text = self.exTeamGuessPageData.gameCount .. "/" .. self.exTeamGuessPageData.totalGameCount
        if self.exTeamGuessPageData and #self.exTeamGuessPageData.games > 0 then
            self.uiElemsBinder.rankListGo:SetActive(true)
            self.uiElemsBinder.emptyNode:SetActive(false)
            self:RefershListAnimatorStart()
            self.rank_list_view:UpdateListData(self.exTeamGuessPageData.games)
        else
            self.uiElemsBinder.rankListGo:SetActive(false)
            self.uiElemsBinder.emptyNode:SetActive(true)
        end
    end
    if self.isTabChange then
        self.rank_list_view:ScrollTo(1)
    end
end

function M:OnClickGuessBtn(itemGo,item_info)
    local isRaceEnd = self.starActivityModel:CheckIsActivityEnd(1,true,true)
    if isRaceEnd then
        return
    end
    UIHelper.ShowView(UIViewDef.StarActivityRacePre,item_info.data)
end

function M:OnInitRaceItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, elemsBinder.guessBtn, self.OnClickGuessBtn, item_info)
    elemsBinder.guessBtnText.text = i18NStr.FLKZ_SCHEDULE_BUTTON_1
    return item_info
end

---@param data ExTeamGameData
function M:OnUpdateRaceItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    self.raceUIelemsBinderMap[item_info.itemGo] = {elemsBinder = elemsBinder,data = data}
    local resultStr = string.format(i18NStr.FLKZ_SCHEDULE_POP_UP_SELECT, data.guessRank)
    local preState
    local serverTime = CommonHelper.GetCurrSrvTime()
    --1.先判断当前时间是否可以开始预赛
    if serverTime > data.guessStartAt then
        --2.判断有没有猜过
        if data.guess then
            if data["end"] then
                --判断结果
                if data.rank == data.guessRank then
                    preState = MatchPreStateType.State3
                else
                    preState = MatchPreStateType.State4
                end
            else
                --可预测
                preState = MatchPreStateType.State2
            end
        else
            --如果没有猜过，而且已经超过开始时间，那么预测已结束
            if serverTime >= data.startAt then
                preState = MatchPreStateType.State6
            else
                --可预测
                preState = MatchPreStateType.State1
            end
        end
    else
        --预测未开始
        preState = MatchPreStateType.State5
    end
    if self.timerTables[item_info.itemGo] then
        self.timerTables[item_info.itemGo]:Clear()
    end
    elemsBinder.pointBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityRace", preState == MatchPreStateType.State1 and "center_item1_hogndian" or "center_item3_hogndian2")
    if preState ==  MatchPreStateType.State1 then
        self:SetBtnShowByState(1,elemsBinder)
        self:AppendMatchPreEndTimer(data.id ,item_info.itemGo)
    elseif preState ==  MatchPreStateType.State2 then
        self:SetBtnShowByState(2,elemsBinder)
        elemsBinder.guessedImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityRace", "yuce_result_3")
        elemsBinder.guessedText.text = string.format("<color=#FFFFFF>%s</color>",i18NStr.FLKZ_SCHEDULE_BUTTON_2)
        elemsBinder.guessedRankText.text = string.format("<color=#FFFFFF>%s</color>",resultStr)
    elseif preState ==  MatchPreStateType.State3 then
        self:SetBtnShowByState(2,elemsBinder)
        elemsBinder.guessedImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityRace", "yuce_result_2")
        elemsBinder.guessedText.text = string.format("<color=#3EFEEA>%s</color>",i18NStr.FLKZ_SCHEDULE_BUTTON_3)
        elemsBinder.guessedRankText.text = string.format("<color=#FFFFFF>%s</color>",resultStr)
    elseif preState ==  MatchPreStateType.State4 then
        self:SetBtnShowByState(2,elemsBinder)
        elemsBinder.guessedImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityRace", "yuce_result_1")
        elemsBinder.guessedText.text = string.format("<color=#BDBDBD>%s</color>",i18NStr.FLKZ_SCHEDULE_BUTTON_4)
        elemsBinder.guessedRankText.text = string.format("<color=#DCDCDC>%s</color>",resultStr)
    elseif preState ==  MatchPreStateType.State5 then
        self:SetBtnShowByState(3,elemsBinder)
        self:AppendMatchPreOpenTimer(data.id,item_info.itemGo)
    elseif preState ==  MatchPreStateType.State6 then
        self:SetBtnShowByState(3,elemsBinder)
        elemsBinder.notOpneText.text = string.format("<color=#BDBDBD>%s</color>",i18NStr.FLKZ_SCHEDULE_BUTTON_9)
    end

    elemsBinder.teamNameText1.text = self:GetTeamNameById(data.players[1])
    elemsBinder.teamNameText2.text = self:GetTeamNameById(data.players[2])
    elemsBinder.teamNameText3.text = self:GetTeamNameById(data.players[3])
    if data["end"] then
        elemsBinder.rankText.text = string.format(i18NStr.FLKZ_SCHEDULE_RANK_DISPLAY,data.rank)
        elemsBinder.scoreText.text = string.format(i18NStr.FLKZ_SCHEDULE_POINT_DISPLAY,data.point / 10)
    else
        elemsBinder.rankText.text = "/"
        elemsBinder.scoreText.text = "/"
    end
    elemsBinder.timeText.text = DateUtil.FormatServerTime9(data.startAt).. "(" ..self:GetStartWeekStr(data.startAt - 24*3600)..")"
    elemsBinder.changciText.text = string.format(i18NStr.FLKZ_SCHEDULE_HANCHAN_DISPLAY,data.round)

    if self.isReadyPlayAnimator and self.animatorPlayNum and self.animatorPlayNum <= 3 then
        elemsBinder.itemRootRect.gameObject:SetActive(false)
        self.timerTable:Append(function()
            if nil == elemsBinder.animator then
                return
            end
            elemsBinder.animator.enabled = true
            elemsBinder.itemRootRect.gameObject:SetActive(true)
            elemsBinder.animator:Play("RankItem",0,0)
        end,self.animatorDelayTime,1)
        self.animatorDelayTime = self.animatorDelayTime + 0.05
        self.animatorPlayNum = self.animatorPlayNum + 1
    else
        elemsBinder.itemRootRect.gameObject:SetActive(true)
        elemsBinder.animator:Update(1)
    end
end

function M:RefershListAnimatorStart()
    self.isReadyPlayAnimator = true
    self.animatorDelayTime = 0.01
    self.animatorPlayNum = 1
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.timerTable:Append(function()
        self.isReadyPlayAnimator = false
    end,0.5,1)
end

function M:GetStartWeekStr(time)
    --0 - 6 = 星期天 - 星期六
    local startWeekNum = math.tointeger(os.date("%w", time))
    return i18NStr["FLKZ_SCHEDULE_WEEK_"..startWeekNum]
end

function M:GetTeamNameById(teamId)
    if nil == teamId then
        return "找不到teamId："..teamId
    end
    return string.format("<color=" .. teamId_to_color[teamId] .. ">%s</color>",i18NStr["FLKZ_TEAM_NAME_"..teamId])
end

---@param state 1没有预测的时候的显示 2预测后的显示 3未开放的显示
function M:SetBtnShowByState(state,elemsBinder)
    elemsBinder.notGuessGo:SetActive(state == 1)
    elemsBinder.guessedGo:SetActive(state == 2)
    elemsBinder.notOpneGo:SetActive(state == 3)
end

function M:AppendMatchPreOpenTimer(raceId,itemGo)
    raceId = itemGo
    if not self.timerTables then
        self.timerTables = {}
    end
    if not self.timerTables[raceId] then
        self.timerTables[raceId] = TimerTable.new()
    else
        self.timerTables[raceId]:Clear()
    end
    self.timerTables[raceId]:Append(function()
        local curElemsBinder = self.raceUIelemsBinderMap[itemGo].elemsBinder -- self.raceUIelemsBinderMap[raceId]
        --local curElemsBinder = self.raceUIelemsBinderMap[raceId]
        local raceData = self.raceUIelemsBinderMap[itemGo].data
        if not curElemsBinder then
            self.timerTables[raceId]:Clear()
            return
        end
       --[[ ---@type ExTeamGameData
        local raceData
        if self.isSelf then
            raceData = self.starActivityModel:GetCurExUserTeamGameDataMap(raceId)
        else
            raceData = self.starActivityModel:GetCurExTeamGameDataMap(raceId)
        end]]
        if not raceData then
            self.timerTables[raceId]:Clear()
            return
        end
        local serverTime = CommonHelper.GetCurrSrvTime()
        local time = raceData.guessStartAt - serverTime
        if time <= 0 then
            time = 0
        end
        curElemsBinder.notOpneText.text = string.format(i18NStr.FLKZ_SCHEDULE_BUTTON_5, DateUtil.FormateLeftTime2(time))
    end,0,-1,nil,nil,true)
end

function M:AppendMatchPreEndTimer(raceId,itemGo)
    raceId = itemGo
    if not self.timerTables then
        self.timerTables = {}
    end
    if not self.timerTables[raceId] then
        self.timerTables[raceId] = TimerTable.new()
    else
        self.timerTables[raceId]:Clear()
    end
    self.timerTables[raceId]:Append(function()
        local curElemsBinder = self.raceUIelemsBinderMap[itemGo].elemsBinder -- self.raceUIelemsBinderMap[raceId]
        local raceData = self.raceUIelemsBinderMap[itemGo].data
        if not curElemsBinder then
            self.timerTables[raceId]:Clear()
            return
        end
        --[[---@type ExTeamGameData
        local raceData
        if self.isSelf then
            raceData = self.starActivityModel:GetCurExUserTeamGameDataMap(raceId)
        else
            raceData = self.starActivityModel:GetCurExTeamGameDataMap(raceId)
        end]]
        if not raceData then
            self.timerTables[raceId]:Clear()
            return
        end
        local serverTime = CommonHelper.GetCurrSrvTime()
        local time = raceData.startAt - serverTime
        if time <= 0 then
            self:RefershNewData()
            self.timerTables[raceId]:Clear()
            return
        end
        curElemsBinder.notGuessText.text = string.format(i18NStr.FLKZ_SCHEDULE_BUTTON_7, DateUtil.FormateLeftTime2(time))
    end,0,-1,nil,nil,true)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTabChange(idx, pre_select_idx)
    local isRaceEnd = self.starActivityModel:CheckIsActivityEnd(1,true,true)
    if isRaceEnd then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    if idx == 10 then
        self.isSelf = true
    else
        self.isSelf = false
    end
    if self.curSelectTab ~= idx then
        self.isTabChange = true
    end
    self.curSelectTab = idx
    self:RefershNewData()
end

function M:RefershNewData()
    if self.isSelf then
        self.starActivityModel:exTeamUserGuessPage()
    else
        self.starActivityModel:exTeamGuessPage(idx_to_mounthStr[self.curSelectTab])
    end
end

function M:OnExpNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.FLHSHelp)
    self.uiElemsBinder.expText.text = FormatUtil.FormatAmout7(expTextNum)
end

function M:OnClickHomeBtn()
    self:Close()
    self.starActivityModel:CloseAllFLHSPanel()
end

function M:OnClickExpBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.12
    pos.x = pos.x - 0.22
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10502], pos)
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.starActivityMainPlayAnimator)
    self:Close()
end

function M:ClearAllTimer()
    for i,timer in pairs(self.timerTables or {}) do
        timer:Clear()
    end
    self.timerTables = {}
end

function M:OnClose()
    local data = self.starActivityModel:GetEXTeamPageData()
    if data and data.guessRed then
        self.starActivityModel:eXTeamPage()
    end
    self:ClearAllTimer()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:GetTabNames()
    local names = {}
    for i=1,#idx_to_mounth do
        local v = idx_to_mounth[i]
        if v == -1 then
            names[i] = i18NStr.FLKZ_SCHEDULE_PREDICTION_MY
        else
            if LocalizationUtil.GetLanguage() == LanguageType.English then
                names[i] = EnglishMonth[v]
            else
                names[i] = string.format(i18NStr.FLKZ_DUEL_MONTH_DISPLAY,v)
            end
        end
    end
    return names
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.topRaceText.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_SCHEDULE_REGULAR_TIME_DISPLAY)
    local names = self:GetTabNames()
    self.tabs:UpdateName(names)
end

return M
