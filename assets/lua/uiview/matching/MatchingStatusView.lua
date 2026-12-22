--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/6 14:37:49
    Comment: 段位战匹配状态界面
]]
local TimerTable = require "Common/TimerTable"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local idx_to_statge_cfg = GameModules.ModelMgr:GetModel(EModelType.Lobby):GetIdxToStageCfg()

local MatchLimiTime = 120

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.uiElemsBinder.matchStatus = self.uiElemsBinder.matchStatus:GetLuaTable()
    self.uiElemsBinder.otherMatchStatus = self.uiElemsBinder.otherMatchStatus:GetLuaTable()
    ---@type LobbyModel
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.autoMatchToogleFlag = csharp.CryptoPrefs.GetInt(InternalEvt.auto_match_btn_flag, 0) == 1 and true or false
    self.autoMatchToogle = UIToggleComp.new(self.uiElemsBinder.autoMatchToggle, self.autoMatchToogleFlag, nil, function(isAutoMatch)
        self:OnAutoMatchToggleChange(isAutoMatch)
    end)
    self.matchTimetables = {
        [3] = {},
        [4] = {}
    }
end

function M:OnShow(isRefersh)
    self.timerTable = TimerTable.new()

    --匹配状态栏是否收起
    self.is_matching_pack = true
    self.start_match_time = nil
    self.start_match_time2 = nil

    self.select_playering_type = EnumDefine.PlayerCount.Four
    self.uiElemsBinder.matchingNode:SetActive(false)
    self:PackMatchStatus()
    if isRefersh == true then
        self:UpdateStageItems()
    else
        self.lobbyModel:ResetMatchingStatus()
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local matchStatus = self.uiElemsBinder.matchStatus
    UITools.AddSelfClickHandle(self, matchStatus.packUpBtn, self.OnClickPackUpBtn)
    UITools.AddSelfClickHandle(self, matchStatus.unPackBtn, self.OnClickUnPackBtn)

    Event.AddSelfListener(self, NetEvt.startStage, self.OnStartStage)
    Event.AddSelfListener(self, NetEvt.cancelStage, self.OnCancelStage)

    Event.AddSelfListener(self, NetEvt.akGameSign, self.OnAKGameSign)
    Event.AddSelfListener(self, NetEvt.akGameCancel, self.OnAKGameCancel)

    Event.AddSelfListener(self, NetEvt.seventeenGameSign, self.OnSeventeenGameSign)
    Event.AddSelfListener(self, NetEvt.seventeenGameCancel, self.OnSeventeenGameCancel)

    Event.AddSelfListener(self, NetEvt.unoGameSign, self.OnUnoGameSign)
    Event.AddSelfListener(self, NetEvt.unoGameCancel, self.OnUnoGameCancel)
    Event.AddSelfListener(self, NetEvt.bleedingGameCancel, self.OnBleedingGameCancel)
    Event.AddSelfListener(self, NetEvt.bleedingGameSign,self.OnBleedingGameSign)
    Event.AddSelfListener(self, NetEvt.mjPracticeBattleMatch,self.OnBleedingGameSign)
    Event.AddSelfListener(self, NetEvt.mjPracticeBattleCancelMatch,self.OnBleedingGameCancel)
    Event.AddSelfListener(self, NetEvt.memoryMahjongGameSign, self.OnMemoryMahjongGameSign)
    Event.AddSelfListener(self, NetEvt.memoryMahjongGameCancel, self.OnMemoryMahjongGameCancel)
    Event.AddSelfListener(self, NetEvt.purgatoryGameSign, self.OnPurgatoryMatchingChanged)
    Event.AddSelfListener(self, NetEvt.purgatoryGameCancel, self.OnPurgatoryMatchingChanged)
    Event.AddSelfListener(self, NetEvt.cmd_purgatory_match_ok, self.OnPurgatoryMatchingChanged)


    Event.AddSelfListener(self, NetEvt.oneGameCancel, self.UpdateStageItems)
    Event.AddSelfListener(self, NetEvt.oneGameSign,self.UpdateStageItems)

    Event.AddSelfListener(self, NetEvt.taiwanGameSign, self.OnTaiwanGameSign)
    Event.AddSelfListener(self, NetEvt.taiwanGameCancel, self.OnTaiwanGameCancel)

    Event.AddSelfListener(self, NetEvt.commandGameSign, self.OnCommandGameSign)
    Event.AddSelfListener(self, NetEvt.commandGameCancel, self.OnCommandGameCancel)

    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)

    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnCMDEnterRoom)
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
    Event.AddSelfListener(self, InternalEvt.enterFriendMatch,self.OnEnterFriendMatch)
    Event.AddSelfListener(self, NetEvt.startMortalAIGame, self.startMortalAIGame)


    Event.AddSelfListener(self, NetEvt.readySelfBuild, self.OnReadySelfBuild)
    Event.AddSelfListener(self, NetEvt.signOfficialMatch, self.OnSignOfficeMatch)
    Event.AddSelfListener(self, InternalEvt.cancelAllMatch, self.CancleAllStage)
    Event.AddSelfListener(self, InternalEvt.hideMatchStatusView, self.HideMatchStatusView)
    Event.AddSelfListener(self, InternalEvt.showMatchStatusView, self.ShowMatchStatusView)
    Event.AddSelfListener(self, InternalEvt.creditDelayQueue, self.DelayQueue)
    Event.AddSelfListener(self, InternalEvt.cancleTaiwanMajongStage, self.CancleTaiwanMajongStage)
    Event.AddSelfListener(self, InternalEvt.checkExraCloseMatch, self.CheckExraCloseMatch)
    Event.AddSelfListener(self, NetEvt.enterAkFriendRoom, self.OnEnterAkFriendRoom)
    Event.AddSelfListener(self, NetEvt.enterMemoryFriendRoom, self.OnEnterAkFriendRoom)
    Event.AddSelfListener(self, InternalEvt.cancelSeventeenStage, self.CancelSeventeenStage)
    Event.AddSelfListener(self, NetEvt.cmd_bleeding_game_matching_cancel, self.OnCmdBleedingGameMatchingCancel)
    Event.AddSelfListener(self, NetEvt.cmd_hide_card_game_matching_cancel, self.OnCmdHideCardGameMatchingCancel)
    

    Event.AddSelfListener(self, NetEvt.startTwStage, self.OnStartTwStage)
    Event.AddSelfListener(self, NetEvt.cancelTwStage, self.OnCancelTwStage)

    --隐牌战
    Event.AddSelfListener(self,NetEvt.hideCardGameSign,self.OnHideCardGameSign)
    Event.AddSelfListener(self,NetEvt.hideCardGameCancel,self.OnHideCardGameCancel)

end

function M:HideMatchStatusView()
    if self.ViewGo ~= nil then
        self.uiElemsBinder.outMatchingTimeTxt.text = "00:00"
        self.ViewGo:SetActive(false)
    end
end

function M:ShowMatchStatusView()
    if self.ViewGo ~= nil then
        self.ViewGo:SetActive(true)
    end
end

--断线重连回来
function M:OnLoginBack()
    if UIHelper.IsViewShow(UIViewDef.Matching) then
        self:OnClose()
        return
    end
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.start_match_timer ~= nil then
        self.start_match_timer:Stop()
        self.start_match_timer = nil
    end
    if self.start_match_timer2 ~= nil then
        self.start_match_timer2:Stop()
        self.start_match_timer2 = nil
    end
    if self.timerTable then
        self.timerTable:Stop()
        self.timerTable = nil
    end
    self:ClearMatchTimer()
    self:CancleAllStage()
    self.lobbyModel:ResetMatchingStatus()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickPackUpBtn()
    self.is_matching_pack = true
    self.uiElemsBinder.matchingAnim:Play("MatchingStatusPanel_Close")
    self:PackMatchStatus()
end

function M:OnClickUnPackBtn()
    self.uiElemsBinder.matchingAnim:Play("MatchingStatusPanel_Open")
    self.is_matching_pack = false
    self:PackMatchStatus()
end

function M:PackMatchStatus()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.unPackBg:SetActive(not self.is_matching_pack )
    uiElemsBinder.packBg:SetActive(self.is_matching_pack )
    local matchStatus = uiElemsBinder.matchStatus
    matchStatus.packUpBtn:SetActive(not self.is_matching_pack)
    matchStatus.unPackBtn:SetActive(self.is_matching_pack)
    self.uiElemsBinder.outMatchingTxt.gameObject:SetActive(self.is_matching_pack)
    self.uiElemsBinder.outMatchingTimeTxt.gameObject:SetActive(self.is_matching_pack)
end

function M:OnAutoMatchToggleChange(isAutoMatch,isNotRefersh)
    self.autoMatchToogleFlag = isAutoMatch
    csharp.CryptoPrefs.SetInt(InternalEvt.auto_match_btn_flag, self.autoMatchToogleFlag and 1 or 0)
    if isAutoMatch == false then
        self:ClearMatchTimer()
        --[[--检测取消掉额外匹配
        local matching_status = self.lobbyModel:GetMatchingStatus()
        for player_count, status in pairs(matching_status) do
            for idx, matching_info in ipairs(status) do
                if idx == 5 or idx == 6 then  --检测炎阳特殊匹配
                    if matching_info.is_matching then
                        local matchIdx = idx
                        local matchInfo = self.lobbyModel:GetStageDataByIdx(matchIdx,player_count)
                        self.lobbyModel:cancelStage(matchInfo.id)
                    end
                end
            end
        end]]
    end
    self:CheckAutoMatchText()
    if isNotRefersh then
        return
    end
    self:CheckAutoMatch()
end

function M:CheckAutoMatchText()
    local isNeedAutoMatch = self:IsNeedAutoMatch()
    if isNeedAutoMatch and self.uiElemsBinder then
        local toogleDesc = i18NStr.MATCHING_OT_1
        local matching_status = self.lobbyModel:GetMatchingStatus()
        for player_count, status in pairs(matching_status) do
            for idx, matching_info in ipairs(status) do
                local curTime = CommonHelper.GetCurrSrvTime()
                local matchTime = matching_info.start_time
                if (idx == 7 or idx == 8) and matching_info.is_matching and curTime - matchTime > MatchLimiTime then  --若炎阳特殊中 文案改一下
                    toogleDesc = i18NStr.MATCHING_OT_2
                end
            end
        end
        self.uiElemsBinder.autoMatchBtnText.text = toogleDesc
    end
end

function M:CheckAutoMatch()
    local isNeedAutoMatch = self:IsNeedAutoMatch()
    if isNeedAutoMatch then
        local matching_status = self.lobbyModel:GetMatchingStatus()
        if self.autoMatchToogleFlag then
            for player_count, status in pairs(matching_status) do
                local curLevel = self.playerModel:GetStageLevelByPlayerCount(player_count)
                if curLevel >= 18 then
                    for idx, matching_info in ipairs(status) do
                        if idx == 7 or idx == 8 then  --检测银河特殊匹配
                            if matching_info.is_matching and not matching_info.is_delay then
                                local curTime = CommonHelper.GetCurrSrvTime()
                                local startedTime = curTime - matching_info.start_time
                                local matchIdx = idx == 7 and 5 or 6
                                local matchInfo = self.lobbyModel:GetStageDataByIdx(matchIdx,player_count)
                                local timerTable = self.matchTimetables[player_count][matchIdx]
                                if startedTime >= MatchLimiTime then
                                    --若匹配时间超过，那么强制匹配炎阳
                                    local matchingInfo = matching_status[player_count][matchIdx]
                                    if matchingInfo and not matchingInfo.is_matching then
                                        self.lobbyModel:startStage(matchInfo.id)
                                        if timerTable then
                                            timerTable:Stop()
                                            self.matchTimetables[player_count][matchIdx] = nil
                                        end
                                    end
                                else
                                    if timerTable == nil then
                                        if self.timerTable == nil then
                                            self.timerTable = TimerTable.new()
                                        end
                                        local timerTable = self.timerTable:Append(function()
                                            self.lobbyModel:startStage(matchInfo.id)
                                        end,MatchLimiTime - startedTime,1)
                                        self.matchTimetables[player_count][matchIdx] = timerTable
                                    end
                                end
                            end
                        end
                    end
                end
            end
        else
            self:ClearMatchTimer()
            --[[--若是没有打开自动匹配开关，那么检测取消掉额外匹配
            for player_count, status in pairs(matching_status) do
                for idx, matching_info in ipairs(status) do
                    if idx == 5 or idx == 6 then  --检测炎阳特殊匹配
                        if matching_info.is_matching then
                            local matchIdx = idx
                            local matchInfo = self.lobbyModel:GetStageDataByIdx(matchIdx,player_count)
                            self.lobbyModel:cancelStage(matchInfo.id)
                        end
                    end
                end
            end]]
        end
        self:CheckAutoMatchText()
    end
end

function M:ClearMatchTimer()
    for playerCount,datas in pairs(self.matchTimetables) do
        for idx,timerTable in pairs(datas) do
            timerTable:Stop()
            timerTable = nil
        end
    end
end

function M:IsNeedAutoMatch()
    local maxLevel = self.playerModel:GetMaxStageLevel()
    return maxLevel >= 18
end

function M:DelayQueue(delayTargetTime)
    self.delayTargetTime = delayTargetTime
    self:UpdateStageItems()
end

function M:OnQueueTimer()
    local leftTime = self.delayTargetTime - CommonHelper.GetCurrSrvTime()
    if leftTime <= 0 then
        self.start_match_timer:Stop()
        self.start_match_timer = nil
        self.lobbyModel:StartMarchFromDelayQueue()
        return
    end
    local timeStr = string.format("<color=#ff0000>%s</color>", DateUtil.FormatTime2HMS(leftTime))
    self.uiElemsBinder.matchStatus.matchingTimeTxt.text = timeStr
    if self.matchTextState == 2 then
        self.uiElemsBinder.outMatchingTimeTxt.text = timeStr
    end
end

function M:OnMatchTimer()
    local matchStatus = self.uiElemsBinder.matchStatus
    local elapse_time = Time.realtimeSinceStartup - self.start_match_time
    local timeStr = DateUtil.FormatTime2HMS(elapse_time)
    matchStatus.matchingTimeTxt.text = timeStr
    if self.matchTextState == 1 then
        self.uiElemsBinder.outMatchingTimeTxt.text = timeStr
    end
    self:CheckAutoMatch()
end

function M:OnOtherMatchTimer()
    local matchStatus = self.uiElemsBinder.otherMatchStatus
    local elapse_time = Time.realtimeSinceStartup - self.start_match_time2
    local timeStr = DateUtil.FormatTime2HMS(elapse_time)
    matchStatus.matchingTimeTxt.text = timeStr
    if self.matchTextState == 3 then
        self.uiElemsBinder.outMatchingTimeTxt.text = timeStr
    end
end

function M:UpdateMatchingItems()
    self.matchTextState = 1  --1:段位战正常匹配， 2：段位战延迟匹配 3：其他匹配
    local matching_count = 0
    local other_matching_count = 0
    local uiElemsBinder = self.uiElemsBinder
    local unPackBgRoot = uiElemsBinder.rankMatchRoot.transform
    local otherMatchRoot = uiElemsBinder.otherMatchRoot.transform

    -- 逃杀使用专属挂起项，真实报名人数固定六人。
    local purgatory = self.lobbyModel:GetPurgatoryMatchStatus()
    if purgatory and purgatory.is_matching then
        other_matching_count = other_matching_count + 1
        local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
        local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
        elemsBinder.nameTxt.text = i18NStr.Kj_Game_Entrance_Title
        elemsBinder.numTxt.text = i18NStr.Kj_Game_Entrance_Number
        UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
        UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickClosePurgatoryMatching, purgatory)
        self.matchTextState = 3
    end

    -- 记忆麻将
    local memoryMahjongMatchStatus = self.lobbyModel:GetMemoryMahjongMatchStatus()
    if memoryMahjongMatchStatus and memoryMahjongMatchStatus.is_matching then
        other_matching_count = other_matching_count + 1
        local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
        local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
        elemsBinder.nameTxt.text = i18NStr.act_kakegurui_event_title_game
        elemsBinder.numTxt.text = i18NStr.MATCHING_VIEW_PLYAER_2
        UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
        UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseMemoryMahjongMatching, memoryMahjongMatchStatus)
        self.matchTextState = 3
    end

    --额外添加隐牌战匹配
    local hidden_status_list = self.lobbyModel:GetAllHiddenWarStatus()
    for k,v in pairs(hidden_status_list or {}) do
        if v.is_matching then
            log("the hidden_status_list is %s",TableUtil.ToString(hidden_status_list))
            other_matching_count = other_matching_count + 1
            local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
            local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
            elemsBinder.nameTxt.text = i18NStr.Tiles_12_name
            elemsBinder.numTxt.text = i18NStr.MATCHING_VIEW_PLYAER_3
            UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
            UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseHiddenWarMatching,v)
            self.matchTextState = 3
        end
    end

    --额外加载智雀学院匹配
    local is_study_matching,match_list = self.lobbyModel:IsMahjongStudyMatch()
    if is_study_matching then
        for k,v in pairs(match_list or {}) do
            other_matching_count = other_matching_count + 1
            local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
            local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
            local stageName = i18NStr.ai_study_academy_name
            local moduleName =  i18NStr["ai_study_academy_pk_element_shortcut_"..v.moduleId]
            elemsBinder.nameTxt.text = stageName
            elemsBinder.numTxt.text = moduleName
            UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
            UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseMahjongStudyMatching,v)
            self.matchTextState = 3
        end
    end

    --额外加载血流玩法的匹配
    local is_bleed_matching,bleed_match_list = self.lobbyModel:IsBleedMahjongMatch()
    if is_bleed_matching then
        for k,v in pairs(bleed_match_list or {}) do
            other_matching_count = other_matching_count + 1
            local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
            local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
            local stageName = i18NStr.Casual_Game_Fury_Waves
            local roundName =  i18NStr.MATCHING_VIEW_PLYAER_4
            local args = {
                [2] = i18NStr.MATCHING_VIEW_ROUND_1,
                [1] =i18NStr.MATCHING_VIEW_ROUND_3
            }
            elemsBinder.nameTxt.text = stageName
            elemsBinder.numTxt.text = args[v.idx]
            UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
            UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseBleedMahjongMatching, v)
            self.matchTextState = 3
        end
    end

    --额外加载悠悠麻将的匹配
    if self.lobbyModel:IsYouYouMahjongMatch() then
        other_matching_count = other_matching_count + 1
        local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
        local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
        local stageName = i18NStr.CHILL_MAHJONG_EVENT_NAME
        local roundName =  i18NStr.MATCHING_VIEW_PLYAER_3
        elemsBinder.nameTxt.text = stageName
        elemsBinder.numTxt.text = roundName
        UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
        UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseYouYouMahjongMatching, self.lobbyModel:GetYouYouMahjongStatus())
        self.matchTextState = 3
    end

    --额外加载十七步的匹配
    local seventeenMatchStatusDatas = self.lobbyModel:GetSeventeenStatus()
    for _, matching_info in pairs(seventeenMatchStatusDatas or {}) do
        if matching_info.is_matching then
            other_matching_count = other_matching_count + 1
            local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
            local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
            local roundName =  matching_info.idx == 1 and i18NStr.MATCHING_VIEW_PLYAER_2 or i18NStr.MATCHING_VIEW_PLYAER_3
            elemsBinder.nameTxt.text = i18NStr.Casual_Game_Seventeen_Steps
            elemsBinder.numTxt.text = roundName
            UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
            UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseSeventeenMatching, matching_info)
            self.matchTextState = 3
        end
    end

    --额外加载AK二麻的匹配
    local ak2pMatchStatusData = self.lobbyModel:GetAK2PStatus()
    if ak2pMatchStatusData and ak2pMatchStatusData.is_matching then
        other_matching_count = other_matching_count + 1
        local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
        local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
        local stageName = i18NStr.act_ak_2p_gamename
        local roundName =  i18NStr.MATCHING_VIEW_PLYAER_2
        elemsBinder.nameTxt.text = stageName
        elemsBinder.numTxt.text = roundName
        UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
        UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseAK2PMatching, ak2pMatchStatusData)
        self.matchTextState = 3
    end
    --额外加载台麻的匹配
    local taiwanMajongMatchStatusDatas = self.lobbyModel:GetTaiwanMahjongStatus()
    for _, matching_info in pairs(taiwanMajongMatchStatusDatas or {}) do
        if matching_info.is_matching then
            other_matching_count = other_matching_count + 1
            local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
            local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
            local stageName = i18NStr.TAI_MAHJONG_ENTRANCE_NAME_1
            local roundName =  i18NStr["TAI_MAHJONG_MATCHING_" .. matching_info.taimaIdx]
            elemsBinder.nameTxt.text = stageName
            elemsBinder.numTxt.text = roundName
            UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
            UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseTaiwanMajongMatching, matching_info)
            self.matchTextState = 3
        end
    end
    --额外加载指令战的匹配
    local commandGameStatusData = self.lobbyModel:GetCommandGameStatus()
    if commandGameStatusData and commandGameStatusData.is_matching then
        other_matching_count = other_matching_count + 1
        local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
        local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
        local stageName = i18NStr.Casual_Game_Command_Title
        local roundName =  i18NStr.MATCHING_VIEW_PLYAER_4
        elemsBinder.nameTxt.text = stageName
        elemsBinder.numTxt.text = roundName
        UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
        UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseCommandGameMatching, commandGameStatusData)
        self.matchTextState = 3
    end

    --额外加载一局战玩法的匹配
    local is_onegame_matching,onegame_match_list = self.lobbyModel:IsOneGameMatch()
    if is_onegame_matching then
        for k,v in pairs(onegame_match_list or {}) do
            other_matching_count = other_matching_count + 1
            local matchGo = UIHelper.GetChildObj(otherMatchRoot, uiElemsBinder.otherMatchItem, other_matching_count)
            local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
            local stageName = i18NStr.ONE_ROUND_ENTRANCE
            elemsBinder.nameTxt.text = stageName
            elemsBinder.numTxt.text = v.isFanquan and i18NStr.ONE_ROUND_VOUCHER_ENTRANCE or i18NStr.ONE_ROUND_COIN_ENTRANCE
            UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
            UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseOneGameMatching, v)
            self.matchTextState = 3
        end
    end

    --额外加载台麻段位战匹配
    local isDelay = false
    local tw_matching_status = self.lobbyModel:GetTwMatchingStatus()
    for _, matching_info in pairs(tw_matching_status) do

        if matching_info.is_matching then
            matching_count = matching_count + 1
            local matchGo = UIHelper.GetChildObj(unPackBgRoot, uiElemsBinder.matchItem, matching_count)
            local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
            elemsBinder.nameTxt.text = i18NStr.TAI_MAHJONG_RANK_ROOM_TYPE_1
            elemsBinder.numTxt.text = i18NStr.MATCHING_VIEW_PLYAER_4
            UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
            UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseTwMaching, matching_info.id)
            if matching_info.is_delay then
                isDelay = true
            end
            self.matchTextState = 1
        end
    end


    local matching_status = self.lobbyModel:GetMatchingStatus()
    for player_count, status in pairs(matching_status) do
        for _, matching_info in ipairs(status) do
            if matching_info.is_matching then
                matching_count = matching_count + 1
                local matchGo = UIHelper.GetChildObj(unPackBgRoot, uiElemsBinder.matchItem, matching_count)
                local elemsBinder = CommonHelper.GetUIElemBinder(matchGo)
                local cfg = idx_to_statge_cfg[_]
                local stageName = i18NStr["MATCHING_VIEW_STATE_TYPE_" .. cfg.stageType]
                local roundName = i18NStr["MATCHING_VIEW_ROUND_" .. cfg.round]
                elemsBinder.nameTxt.text = stageName .. roundName
                elemsBinder.numTxt.text = i18NStr["MATCHING_VIEW_PLYAER_" .. player_count]
                UITools.RemoveSelfClickHandle(self, elemsBinder.closeBtn)
                UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickCloseMatching, _, player_count)
                if matching_info.is_delay then
                    isDelay = true
                end
                self.matchTextState = 1
            end
        end
    end

    if isDelay then
        self.matchTextState = 2
    end

    UIHelper.HideLeftObj(otherMatchRoot, other_matching_count)
    UIHelper.HideLeftObj(unPackBgRoot, matching_count)
    if matching_count + other_matching_count <= 0 then
        self.uiElemsBinder.outMatchingTimeTxt.text = "00:00"
        self.uiElemsBinder.matchingNode:SetActive(false)
    end
end

function M:OnClickCloseMatching(go, idx, player_count)
    local stage_data = self.lobbyModel:GetStageDataByIdx(idx, player_count)
    self:CancleStageByID(stage_data.id)
    self:CheckExraCloseMatch(idx, player_count)
end

function M:OnClickCloseTwMaching(go,id)
    self.lobbyModel:cancelTwStage(id)
end

function M:CheckExraCloseMatch(idx, player_count)
    local curLevel = self.playerModel:GetStageLevelByPlayerCount(player_count)
    local isCanAutoMatch = curLevel >= 18
    if isCanAutoMatch then
        --需要检测炎阳关闭的话，关掉勾选按钮
        if idx == 5 or idx == 6 then
            self.autoMatchToogle:SetSelect(false)
            self:OnAutoMatchToggleChange(false,true)
            self:ClearMatchTimer()
        end
        --如果关闭的是银河场，额外关掉炎阳场
        if idx == 7 or idx == 8 then
            local matchingInfo = self.lobbyModel:GetMatchingStatusByIdx(idx - 2,player_count)
            if self.matchTimetables[player_count][idx - 2] then
                self.matchTimetables[player_count][idx - 2]:Stop()
                self.matchTimetables[player_count][idx - 2] = nil
            end
            if matchingInfo and matchingInfo.is_matching then
                local matchingInfo_stage_data = self.lobbyModel:GetStageDataByIdx(idx - 2, player_count)
                self:CancleStageByID(matchingInfo_stage_data.id)
            end
        end
    end
end

function M:OnClickCloseYouYouMahjongMatching(go, matching_info)
    ---@type YouYouMahjongModel
    local youYouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)
    youYouMahjongModel:unoGameCancel(matching_info.matchID, matching_info.configID)
end

function M:OnClickCloseBleedMahjongMatching(go,matching_info)
    local bleedMahjongModel = GameModules.ModelMgr:GetModel(EModelType.BleedMahjongModel)
    bleedMahjongModel:bleedingGameCancel(matching_info.matchID,matching_info.configID,matching_info.chang_ci)
end

function M:OnClickCloseMahjongStudyMatching(go,matching_info)
    local mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    mahjongStudyModel:mjPracticeBattleCancelMatch({matching_info.configID})
end

function M:OnClickCloseOneGameMatching(go,matching_info)
    ---@type OneRoundFightModel
    local oneRoundFightModel = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)
    oneRoundFightModel:oneGameCancel(matching_info.configID)
end

function M:OnClickCloseSeventeenMatching(go, matching_info)
    ---@type SeventeenModel
    local seventeenModel = GameModules.ModelMgr:GetModel(EModelType.SeventeenModel)
    seventeenModel:seventeenGameCancel(matching_info.matchID,matching_info.configID)
end

function M:OnClickCloseAK2PMatching(go, matching_info)
    ---@type AK2PModel
    local ak2PModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)
    ak2PModel:akGameCancel(matching_info.matchID,matching_info.configID)
end

-- 取消单独一项逃杀报名，实际状态由独立协议响应更新。
---@param matchingInfo KJPurgatoryMatchingStatus
function M:OnClickClosePurgatoryMatching(go, matchingInfo)
    GameModules.ModelMgr:GetModel(EModelType.KJGameModel):purgatoryGameCancel(matchingInfo.configID)
end

-- 独立协议事件更新公共挂起面板，不改变其他玩法列表。
function M:OnPurgatoryMatchingChanged()
    self:UpdateStageItems()
end

function M:OnClickCloseMemoryMahjongMatching(go, matchingInfo)
    local memoryMahjongModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
    memoryMahjongModel:memoryGameCancel()
end

function M:OnClickCloseTaiwanMajongMatching(go, matching_info)
    --[[local stage_data = self.lobbyModel:GetStageDataByIdx(idx, player_count)
    self:CancleStageByID(stage_data.id)]]
    local taiwanMahjongModel = GameModules.ModelMgr:GetModel(EModelType.TaiwanMahjongModel)
    taiwanMahjongModel:taiwanGameCancel(matching_info.matchID,matching_info.configID)
end

function M:OnClickCloseCommandGameMatching(go, matching_info)
    --[[local stage_data = self.lobbyModel:GetStageDataByIdx(idx, player_count)
    self:CancleStageByID(stage_data.id)]]
    self.lobbyModel:commandGameCancel(matching_info.matchID,matching_info.configID)
end

function M:OnClickCloseHiddenWarMatching(go,matching_info)
    self.lobbyModel:hideCardGameCancel(matching_info.matchID,matching_info.configID)
end

function M:CancleStageByID(classifyID)
    --local statusData = self.lobbyModel:GetSingleMatchingStatusByID(classifyID)
    --if statusData and statusData.is_delay then
    --    statusData.is_delay = nil
    --    statusData.is_matching = false
    --    self:UpdateStageItems()
    --    return
    --end
    self.lobbyModel:cancelStage(classifyID)
end

function M:CancleAllStage()
    local matching_status = self.lobbyModel:GetMatchingStatus()
    if matching_status ~= nil then
        for player_count, status in pairs(matching_status) do
            for __, matching_info in ipairs(status) do
                if matching_info.is_matching then
                    local stage_data = self.lobbyModel:GetStageDataByIdx(__, player_count)
                    self:CancleStageByID(stage_data.id)
                    --GameModules.ModelMgr:GetModel(EModelType.Lobby):cancelStage(matching_info.data.id)
                end
            end
        end
    end
    --额外取消炼狱逃杀
    local purgatory = self.lobbyModel:GetPurgatoryMatchStatus()
    if purgatory and purgatory.is_matching then
        GameModules.ModelMgr:GetModel(EModelType.KJGameModel):purgatoryGameCancel(purgatory.configID)
    end

    -- 记忆麻将的匹配状态独立于通用段位场，统一取消匹配时需主动请求取消报名。
    local memoryMahjongMatchStatus = self.lobbyModel:GetMemoryMahjongMatchStatus()
    if memoryMahjongMatchStatus and memoryMahjongMatchStatus.is_matching then
        local memoryMahjongModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
        memoryMahjongModel:memoryGameCancel()
    end
    
    --额外取消雀道修行
    local mahjongStudyMatchStatusData = self.lobbyModel:GetMahjongStudyStatus()
    if mahjongStudyMatchStatusData and #mahjongStudyMatchStatusData > 0 then
        local args = {}
        for k,v in pairs(mahjongStudyMatchStatusData or {}) do
            if v.is_matching then
                table.insert(args,v.configID)
            end
        end
        if #args > 0 then
            local mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
            mahjongStudyModel:mjPracticeBattleCancelMatch(args)
        end
    end

    --额外取消一局战玩法的匹配
    local is_onegame_matching,onegame_match_list = self.lobbyModel:IsOneGameMatch()
    if is_onegame_matching then
        ---@type OneRoundFightModel
        local oneRoundFightModel = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)
        for k,v in pairs(onegame_match_list or {}) do
            oneRoundFightModel:oneGameCancel(v.configID)
        end
    end

    --额外取消血流玩法的匹配
    local is_bleed_matching,bleed_match_list = self.lobbyModel:IsBleedMahjongMatch()
    if is_bleed_matching then
        local bleedMahjongModel = GameModules.ModelMgr:GetModel(EModelType.BleedMahjongModel)
        for k,v in pairs(bleed_match_list or {}) do
            bleedMahjongModel:bleedingGameCancel(v.matchID,v.configID,v.chang_ci)
        end
    end

    --额外取消悠悠麻将的匹配
    local youYouMahjongMatchStatusData = self.lobbyModel:GetYouYouMahjongStatus()
    if youYouMahjongMatchStatusData and youYouMahjongMatchStatusData.is_matching then
        ---@type YouYouMahjongModel
        local youYouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)
        youYouMahjongModel:unoGameCancel(youYouMahjongMatchStatusData.matchID, youYouMahjongMatchStatusData.configID)
    end
    --额外取消十七步的匹配
    local seventeenMatchStatusDatas = self.lobbyModel:GetSeventeenStatus()
    for _, matching_info in pairs(seventeenMatchStatusDatas or {}) do
        if matching_info.is_matching then
            ---@type SeventeenModel
            local seventeenModel = GameModules.ModelMgr:GetModel(EModelType.SeventeenModel)
            seventeenModel:seventeenGameCancel(matching_info.matchID,matching_info.configID)
        end
    end
    --额外取消AK二麻的匹配
    local ak2pMatchStatusData = self.lobbyModel:GetAK2PStatus()
    if ak2pMatchStatusData and ak2pMatchStatusData.is_matching then
        ---@type AK2PModel
        local ak2PModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)
        ak2PModel:akGameCancel(ak2pMatchStatusData.matchID,ak2pMatchStatusData.configID)
    end
    --额外取消台麻的匹配
    local taiwanMajongMatchStatusDatas = self.lobbyModel:GetTaiwanMahjongStatus()
    for _, matching_info in pairs(taiwanMajongMatchStatusDatas or {}) do
        if matching_info.is_matching then
            local taiwanMahjongModel = GameModules.ModelMgr:GetModel(EModelType.TaiwanMahjongModel)
            taiwanMahjongModel:taiwanGameCancel(matching_info.matchID,matching_info.configID)
        end
    end
    --额外取消指令战的匹配
    local commandGameStatusData = self.lobbyModel:GetCommandGameStatus()
    if commandGameStatusData and commandGameStatusData.is_matching then
        self.lobbyModel:commandGameCancel(commandGameStatusData.matchID,commandGameStatusData.configID)
    end

    --取消台麻段位战匹配
    local tw_matching_status = self.lobbyModel:GetTwMatchingStatus()
    for k,info in pairs(tw_matching_status or {}) do
        if info.is_matching then
            self.lobbyModel:cancelTwStage(info.id)
        end
    end

    --取消隐牌战匹配
    local hidden_war_status = self.lobbyModel:GetAllHiddenWarStatus()
    for k,info in pairs(hidden_war_status or {}) do
        if info.is_matching then
            self.lobbyModel:hideCardGameCancel(info.matchID,info.configID)
        end
    end

end

function M:CancleTaiwanMajongStage()
    --额外取消台麻的匹配
    local taiwanMajongMatchStatusDatas = self.lobbyModel:GetTaiwanMahjongStatus()
    for _, matching_info in pairs(taiwanMajongMatchStatusDatas or {}) do
        if matching_info.is_matching then
            local taiwanMahjongModel = GameModules.ModelMgr:GetModel(EModelType.TaiwanMahjongModel)
            taiwanMahjongModel:taiwanGameCancel(matching_info.matchID,matching_info.configID)
        end
    end
end

function M:CancelSeventeenStage()
    --额外取消十七步的匹配
    local seventeenMatchStatusDatas = self.lobbyModel:GetSeventeenStatus()
    for _, matching_info in pairs(seventeenMatchStatusDatas or {}) do
        if matching_info.is_matching then
            ---@type SeventeenModel
            local seventeenModel = GameModules.ModelMgr:GetModel(EModelType.SeventeenModel)
            seventeenModel:seventeenGameCancel(matching_info.matchID,matching_info.configID)
        end
    end
end

function M:OnCmdBleedingGameMatchingCancel(data)
    local bleedMahjongModel = GameModules.ModelMgr:GetModel(EModelType.BleedMahjongModel)
    bleedMahjongModel:bleedingGameCancel(data.matchID,data.configID,data.chang_ci)
end

function M:OnCmdHideCardGameMatchingCancel(data)
    self.lobbyModel:hideCardGameCancel(data.matchID,data.configID)
end

function M:UpdateStageItems()
    local is_matching = false
    local isRankMating = false
    local is_delay_queue = false
    local matching_status = self.lobbyModel:GetMatchingStatus()
    local isNeedShowToogle = false
    for player_count, status in pairs(matching_status) do
        for idx, info in ipairs(status) do
            if info.is_matching then
                is_matching = true
                isRankMating = true
                if info.is_delay then
                    is_delay_queue = true
                end
                --检测下方勾选是否显示
                local curLevel = self.playerModel:GetStageLevelByPlayerCount(player_count)
                if curLevel >= 18 then
                    isNeedShowToogle = true
                end
            end
        end
    end

    --台
    local matching_status = self.lobbyModel:GetTwMatchingStatus()
    for _, status in pairs(matching_status) do
        if status.is_matching then
            is_matching = true
            isRankMating = true
            if status.is_delay then
                is_delay_queue = true
            end
        end
    end

    self.uiElemsBinder.autoMatchBtnLyout:SetActive(isNeedShowToogle)
    local isOtherMating

    local purgatory = self.lobbyModel:GetPurgatoryMatchStatus()
    if purgatory and purgatory.is_matching then
        isOtherMating = true
    end

    -- 额外加载记忆麻将的挂起匹配状态。
    local memoryMahjongMatchStatus = self.lobbyModel:GetMemoryMahjongMatchStatus()
    if memoryMahjongMatchStatus and memoryMahjongMatchStatus.is_matching then
        isOtherMating = true
    end

    --额外加载一局战的匹配
    if self.lobbyModel:IsOneGameMatch() then
        isOtherMating = true
    end

    --额外加载血流麻将的匹配
    if self.lobbyModel:IsBleedMahjongMatch() then
        isOtherMating = true 
    end

    --额外加载悠悠麻将的匹配
    if self.lobbyModel:IsYouYouMahjongMatch() then
        isOtherMating = true
    end

    --额外加载十七步的匹配
    local seventeenMatchStatusDatas = self.lobbyModel:GetSeventeenStatus()
    for _, matching_info in pairs(seventeenMatchStatusDatas or {}) do
        if matching_info.is_matching then
            isOtherMating = true
            break
        end
    end
    --额外加载AK二麻的匹配
    local ak2PMatchStatusData = self.lobbyModel:GetAK2PStatus()
    if ak2PMatchStatusData and ak2PMatchStatusData.is_matching then
        isOtherMating = true
    end
    --额外加载台麻的匹配
    local taiwanMajongMatchStatusDatas = self.lobbyModel:GetTaiwanMahjongStatus()
    for _, matching_info in pairs(taiwanMajongMatchStatusDatas or {}) do
        if matching_info.is_matching then
            --is_matching = true
            isOtherMating = true
            break
        end
    end
    --额外加载指令战的匹配
    local commandGameStatusData = self.lobbyModel:GetCommandGameStatus()
    if commandGameStatusData and commandGameStatusData.is_matching then
        --is_matching = true
        isOtherMating = true
    end
    
    local mahjongStudyStatusData = self.lobbyModel:GetMahjongStudyStatus()
    for k,v in pairs(mahjongStudyStatusData or {}) do
        if v.is_matching then
            isOtherMating = true
           break
        end
    end

    --额外加载隐牌战
    local hideWarStatus = self.lobbyModel:GetAllHiddenWarStatus()
    for k,v in pairs(hideWarStatus or {}) do
        if v.is_matching then
            isOtherMating = true
           break
        end
    end

    --[[if isRankMating or isOtherMating then
        self.uiElemsBinder.matchingAnim:Play("MatchingStatusPanel_Open")
    end]]

    self.uiElemsBinder.otherMatchRoot:SetActive(isOtherMating)
    self.uiElemsBinder.otherMatchTimeRoot:SetActive(isOtherMating)
    if isOtherMating then
        --其他匹配
        self.uiElemsBinder.otherMatchStatus.matchingTxt.text = i18NStr.MATCHING_VIEW_MATCHING
        if self.start_match_time2 == nil and isOtherMating then
            self.start_match_time2 = Time.realtimeSinceStartup
            if self.start_match_timer2 ~= nil then
                self.start_match_timer2:Stop()
            end
            self.start_match_timer2 = Timer.New(self.OnOtherMatchTimer, 1, -1, false, self)
            self.start_match_timer2:Start()
            self.uiElemsBinder.otherMatchStatus.matchingTimeTxt.text = "00:00"
        end
    else
        if self.start_match_timer2 ~= nil then
            self.start_match_timer2:Stop()
            self.start_match_timer2 = nil
        end
        self.start_match_time2 = nil
    end

    self.uiElemsBinder.rankMatchRoot:SetActive(isRankMating)
    self.uiElemsBinder.matchTimeRoot:SetActive(isRankMating)
    if isRankMating then
        if is_delay_queue then
            self.uiElemsBinder.matchTimeRoot:SetActive(true)
            self.uiElemsBinder.matchStatus.matchingTxt.text = string.format("<color=#38b2e8>%s</color>",i18NStr.reputation_tips_013)
            if self.start_match_timer ~= nil then
                self.start_match_timer:Stop()
            end
            self.start_match_timer = Timer.New(self.OnQueueTimer, 1, -1, false, self)
            self.start_match_timer:Start()
            self:OnQueueTimer()
            self.uiElemsBinder.matchingIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingNew", "Duan_icon_match_2")
        else
            if self.start_match_time == nil then
                self.uiElemsBinder.matchStatus.matchingTxt.text = i18NStr.MATCHING_VIEW_MATCHING
                self.start_match_time = Time.realtimeSinceStartup
                self.start_match_timer = Timer.New(self.OnMatchTimer, 1, -1, false, self)
                self.start_match_timer:Start()
                self.uiElemsBinder.matchStatus.matchingTimeTxt.text = "00:00"
                self.uiElemsBinder.matchingIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingNew", "Duan_icon_match_0")
            end
        end
    else
        if self.start_match_timer ~= nil then
            self.start_match_timer:Stop()
            self.start_match_timer = nil
        end
        self.start_match_time = nil
    end
    local isShow = isRankMating or isOtherMating
    self.uiElemsBinder.matchingNode:SetActive(isShow)
    if not isShow then
        self.uiElemsBinder.outMatchingTimeTxt.text = "00:00"
    end
    self:UpdateMatchingItems()
    self:UpdateOutMatchingInfo()
end

function M:UpdateOutMatchingInfo()
    if self.matchTextState == 1 then
        self.uiElemsBinder.outMatchingTxt.text = i18NStr.MATCHING_VIEW_MATCHING
        self.uiElemsBinder.outIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingNew", "Duan_icon_match_0")
    elseif self.matchTextState == 2 then
        self.uiElemsBinder.outMatchingTxt.text = string.format("<color=#38b2e8>%s</color>",i18NStr.reputation_tips_013)
        self.uiElemsBinder.outIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingNew", "Duan_icon_match_2")
    elseif self.matchTextState == 3 then
        self.uiElemsBinder.outMatchingTxt.text = string.format("<color=#87C233>%s</color>",i18NStr.MATCHING_VIEW_MATCHING)
        self.uiElemsBinder.outIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingNew", "Duan_icon_match_1")
    end
end

function M:OnStartStage(success, classifyID)
    if success then
        self:UpdateStageItems()
        self:CheckAutoMatchText()
    end
end

function M:OnStartTwStage(success,classifyID)
    if success then
        self:UpdateStageItems()
        self:CheckAutoMatchText()
    end
end

function M:OnCancelTwStage(success,classifyID)
    if success then
        self:UpdateStageItems()
        self:CheckAutoMatchText()
    end 
end

function M:OnHideCardGameSign()
    self:UpdateStageItems()  
end

function M:OnHideCardGameCancel()
    self:UpdateStageItems() 
end

function M:OnCancelStage(success, classifyID)
    if success then
        self:UpdateStageItems()
        self:CheckAutoMatchText()
    end 
end

function M:OnSeventeenGameSign()
    self:UpdateStageItems()
end

function M:OnUnoGameSign()
    self:UpdateStageItems()
end

function M:OnUnoGameCancel()
    self:UpdateStageItems()
end

function M:OnBleedingGameCancel()
    self:UpdateStageItems()
end

function M:OnBleedingGameSign()
    self:UpdateStageItems()
end

function M:OnMemoryMahjongGameSign()
    self:UpdateStageItems()
end

function M:OnMemoryMahjongGameCancel()
    self:UpdateStageItems()
end

function M:OnSeventeenGameCancel()
    self:UpdateStageItems()
end

function M:OnAKGameSign()
    self:UpdateStageItems()
end

function M:OnAKGameCancel()
    self:UpdateStageItems()
end

function M:OnTaiwanGameSign()
    self:UpdateStageItems()
end

function M:OnTaiwanGameCancel()
    self:UpdateStageItems()
end

function M:OnCommandGameSign()
    self:UpdateStageItems()
end

function M:OnCommandGameCancel()
    self:UpdateStageItems()
end

function M:OnCMDEnterRoom()
    --正常进入不需要关闭
    self.lobbyModel:ResetMatchingStatus()
    self:Close()
end

--[[
    牌谱 观战进入时候取消匹配
]]
function M:OnGetRoomData()
    -- self:CancleAllStage()
end

function M:OnReadySelfBuild()
    self:CancleAllStage()
    self:Close()
end

function M:OnSignOfficeMatch()
    self:CancleAllStage()
    self:Close()
end

--友人战取消匹配
function M:OnEnterFriendMatch()
    self:CancleAllStage()
    self:Close()
end

function M:OnEnterAkFriendRoom()
    self:CancleAllStage()
    self:Close()
end

function M:startMortalAIGame()
    self:CancleAllStage()
    self:Close()
end


function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    self:UpdateStageItems()
    self:CheckAutoMatchText()
    self.uiElemsBinder.matchStatus.matchingTxt.text = i18NStr.MATCHING_VIEW_MATCHING
end

return M
