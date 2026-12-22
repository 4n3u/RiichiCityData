--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/27 20:36:46
    Comment: 自建賽管理主頁
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

local sontest_set = {
    [0] = "TOURNAMENT_CREATE_PLAY_MODE_1",
    [1] = "TOURNAMENT_CREATE_PLAY_MODE_2",
    [2] = "TOURNAMENT_CREATE_PLAY_MODE_3"
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.set_eles = {}
    for k,v in pairs(uiElemsBinder.sets or {}) do
        local ele = CommonHelper.GetUIElemBinder(v)
        table.insert(self.set_eles,ele)
    end
    self.close_win = false
    self.timerTable = nil
end

function M:OnShow()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    self.timerTable = TimerTable.new()
    self:UpdateInfo()
    --剛進來都是未準備狀態
    self.is_ready = false
    self:UpdateReadyState(self.is_ready)
    local cur_enter_build_data = matchModel:GetCurBuildData()
    self.timerTable:Append(function ()        
        --每隔5s请求一次人数数据
        self.matchModel:selfOnlineInfo(cur_enter_build_data.matchID)
    end,5,-1)
end

function M:OnRefresh()
    local matchModel = self.matchModel
    local cur_enter_build_data = matchModel:GetCurBuildData()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    matchModel:enterSelfBuild(cur_enter_build_data.matchID)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.more_btn, self.OnClickMoreBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.clean_btn, self.OnClickClean)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ready_btn, self.OnClickReady)
    UITools.AddSelfClickHandle(self, uiElemsBinder.wait_btn, self.OnClickWait)
    UITools.AddSelfClickHandle(self, uiElemsBinder.deleteBtn, self.OnClickDelete)

    Event.AddSelfListener(self, NetEvt.cancelMatchReady, self.OnCancelMatchReady)
    Event.AddSelfListener(self, NetEvt.readySelfBuild, self.OnReadySelfBuild)
    Event.AddSelfListener(self, NetEvt.enterSelfBuild, self.OnEnterSelfBuild)
    Event.AddSelfListener(self, NetEvt.changeSelfCfg,self.OnChangeSelfCfg)
    Event.AddSelfListener(self, NetEvt.resetSelfMatch, self.OnResetSelfMatch)
    Event.AddSelfListener(self, NetEvt.selfOnlineInfo, self.OnSelfOnlineInfo)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnCMDEnterRoom)
    Event.AddSelfListener(self, InternalEvt.enter_friend_room_ready, self.OnEnterFriendRoomReady)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.is_ready and self.matchModel.isKickout == false then
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:readySelfBuild(cur_enter_build_data.matchID, true)
    end

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self.matchModel.isKickout = false;
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateInfo()

    local uiElemsBinder = self.uiElemsBinder
    local matchModel = self.matchModel
    local cur_enter_build_data = matchModel:GetCurBuildData()
    if cur_enter_build_data == nil then
        return
    end

    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local is_owner = my_user_id == cur_enter_build_data.ownerID
    local isAdmin = cur_enter_build_data.isAdmin or is_owner

    if isAdmin then
        uiElemsBinder.more_txt.text = i18NStr.FRIEND_ROOM_BTN_CHANGE_RULE
        uiElemsBinder.clean_btn:SetActive(true)
        uiElemsBinder.deleteBtn:SetActive(true)
    else
        uiElemsBinder.more_txt.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_3
        uiElemsBinder.clean_btn:SetActive(false)
        uiElemsBinder.deleteBtn:SetActive(false)
    end

    local matchInfo = cur_enter_build_data.matchInfo

    local start_time_str = DateUtil.FormatServerTime(matchInfo.startTime)
    local end_time_str = DateUtil.FormatServerTime(matchInfo.endTime)
    uiElemsBinder.day_txt.text = string.format("%s - %s", start_time_str, end_time_str)

    uiElemsBinder.roud_txt.text = i18NStr[sontest_set[matchInfo.fightType]]
    
    if matchInfo.playerCount == 2 then
        uiElemsBinder.shi_duan_txt.text = string.format("%s", i18NStr["MATCHING_VIEW_PLYAER_" .. matchInfo.playerCount])
        uiElemsBinder.chi_bao_bg:SetActive(false)
        uiElemsBinder.moreRtf.anchoredPosition = Vector3.New(178,185,0)
        uiElemsBinder.cleanRtf.anchoredPosition = Vector3.New(408,185,0)
        uiElemsBinder.chi_num_txt.text = ""
    elseif matchInfo.GameMode == EnumDefine.GameModeType.TaiWan then
        uiElemsBinder.chi_bao_bg:SetActive(true)
        uiElemsBinder.moreRtf.anchoredPosition = Vector3.New(378.3,185,0)
        uiElemsBinder.cleanRtf.anchoredPosition = Vector3.New(608.3,185,0)
        local round_name = {
            [1] = i18NStr.TAI_MAHJONG_CREATE_ROUND_2,
            [3] = i18NStr.TAI_MAHJONG_CREATE_ROUND_1
        }
        uiElemsBinder.chi_bao_bg:SetActive(false)
        uiElemsBinder.shi_duan_txt.text = string.format("%s%s", i18NStr["MATCHING_VIEW_PLYAER_" .. matchInfo.playerCount],round_name[matchInfo.round])
    else
        uiElemsBinder.chi_bao_bg:SetActive(true)
        uiElemsBinder.moreRtf.anchoredPosition = Vector3.New(378.3,185,0)
        uiElemsBinder.cleanRtf.anchoredPosition = Vector3.New(608.3,185,0)
        uiElemsBinder.shi_duan_txt.text = string.format("%s%s", i18NStr["MATCHING_VIEW_PLYAER_" .. matchInfo.playerCount], GameHelper.RoundTypeToName(matchInfo.round))
    end
    
    uiElemsBinder.oper_time_txt.text = string.format("%s+%s%s", matchInfo.operFixedTime, matchInfo.operVarTime, i18NStr.COMMON_NAME_SECOND)
    uiElemsBinder.des_txt.text = matchInfo.briefIntroduction
    uiElemsBinder.chi_num_txt.text = i18NStr["TOURNAMENT_CREATE_CHI_" .. matchInfo.numRedCard]

    if cur_enter_build_data.rank <= 0 then
        uiElemsBinder.my_rank_txt.text = "--"
    else
        uiElemsBinder.my_rank_txt.text = cur_enter_build_data.rank
    end
    if cur_enter_build_data.roomSize ~= nil and cur_enter_build_data.roomSize > 0 then
        uiElemsBinder.play_count_txt.text = cur_enter_build_data.roomSize
    else
        uiElemsBinder.play_count_txt.text = "--"
    end
    
    uiElemsBinder.total_points_txt.text = cur_enter_build_data.rankScore / 10
    local late_rank_str
    local lateRoomRank = cur_enter_build_data.lateRoomRank
    if lateRoomRank ~= nil and #lateRoomRank > 0 then
        late_rank_str = ""
        for _, rank in ipairs(cur_enter_build_data.lateRoomRank) do
            if _ == #lateRoomRank then
                late_rank_str = late_rank_str .. rank
            else
                late_rank_str = late_rank_str .. rank .. "/"
            end
        end
    else
        late_rank_str = "-/-/-/-/-"
    end
    
    uiElemsBinder.total_rank_txt.text = late_rank_str
    uiElemsBinder.online_num_txt.text = cur_enter_build_data.startedSize
    uiElemsBinder.online_name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_9 .. cur_enter_build_data.onlineSize
    --+个人赛
    --新值
    local ele = self.set_eles[1]
    local ele2 = self.set_eles[2]
    local ele3 = self.set_eles[3]
    local ele4 = self.set_eles[4]

    if matchInfo.fightType == 0  or matchInfo.fightType == 1 then
        -- 合计总分
        ele.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_5
        ele.val.text = cur_enter_build_data.rank <= 0 and "--" or  cur_enter_build_data.rank

        if matchInfo.RankType == 1 then
            --合计总分
            ele2.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_14
            if cur_enter_build_data.roomSize <= 0 then
                ele2.val.text = "--"
            else
                ele2.val.text = cur_enter_build_data.rankScore / 10
            end
            ele3.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_6
            ele3.val.text =  cur_enter_build_data.roomSize <= 0 and "--" or  cur_enter_build_data.roomSize
            ele4.name.text = ""
            ele4.val.text = ""
        end

        if  matchInfo.RankType == 2 then
            --获得1位个数 
            ele2.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_17
            if cur_enter_build_data.roomSize <= 0 then
                ele2.val.text = "--"
            else
                ele2.val.text = cur_enter_build_data.rankScore
            end
            ele3.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_6
            ele3.val.text = cur_enter_build_data.roomSize <= 0 and "--" or cur_enter_build_data.roomSize
            ele4.name.text = ""
            ele4.val.text = ""
        end

        if  matchInfo.RankType == 3 then
            --连续x战
            ele2.name.text = string.format(i18NStr.BUILD_MAINPAGE_PREFAB_NAME_12,matchInfo.ContinuousX)
            if cur_enter_build_data.roomSize <= 0  then
                ele2.val.text = "--"
            else
                ele2.val.text =  cur_enter_build_data.rankScore / 10
            end

            ele3.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_6
            ele3.val.text = cur_enter_build_data.roomSize <= 0 and "--" or cur_enter_build_data.roomSize
            ele4.name.text =  string.format(i18NStr.BUILD_MAINPAGE_PREFAB_NAME_13,matchInfo.ContinuousX)
            local late_rank_str
            local lateRoomRank = cur_enter_build_data.lateRoomRank
            if lateRoomRank ~= nil and #lateRoomRank > 0 then
                late_rank_str = ""
                for _, rank in ipairs(cur_enter_build_data.lateRoomRank) do
                    if _ == #lateRoomRank then
                        late_rank_str = late_rank_str .. rank
                    else
                        late_rank_str = late_rank_str .. rank .. "/"
                    end
                end
            else
                late_rank_str = "--"
            end
            ele4.val.text = late_rank_str
        end

        if matchInfo.RankType == 4 then
            --祝仪
            ele2.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_18
            if  cur_enter_build_data.roomSize <= 0 then
                ele2.val.text =  "--"
            else
                ele2.val.text =  cur_enter_build_data.rankScore 
            end
            ele3.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_6
            ele3.val.text =  cur_enter_build_data.roomSize <= 0 and "--" or  cur_enter_build_data.roomSize
            ele4.name.text = ""
            ele4.val.text = ""
        end
    else
        --团队赛
        ele.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_16
        ele.val.text = cur_enter_build_data.rank <= 0 and "--" or cur_enter_build_data.rank

        ele2.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_15
        ele2.val.text =  cur_enter_build_data.teamName == "" and "--" or cur_enter_build_data.teamName

        if matchInfo.RankType == 1 then
            --合计总分
            ele3.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_6
            ele3.val.text =  cur_enter_build_data.roomSize <= 0 and "--" or cur_enter_build_data.roomSize
            ele4.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_14
            if cur_enter_build_data.roomSize <= 0 then
                ele4.val.text = "--"
            else
                ele4.val.text = cur_enter_build_data.rankScore / 10
            end
        end

        if  matchInfo.RankType == 2 then
            --获得1位个数
            ele3.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_6
            ele3.val.text =  cur_enter_build_data.roomSize <= 0 and "--" or cur_enter_build_data.roomSize
            ele4.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_17
            if cur_enter_build_data.roomSize <= 0 then
                ele4.val.text = "--"
            else
                ele4.val.text = cur_enter_build_data.rankScore
            end
        end

        if  matchInfo.RankType == 3 then
            --连续x战
            ele3.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_6
            ele3.val.text =  cur_enter_build_data.roomSize <= 0 and "--" or  cur_enter_build_data.roomSize

            ele4.name.text = string.format(i18NStr.BUILD_MAINPAGE_PREFAB_NAME_12,matchInfo.ContinuousX)
            if cur_enter_build_data.roomSize <= 0 then
                ele4.val.text = "--"
            else
                ele4.val.text = cur_enter_build_data.rankScore / 10
            end
        end

        if matchInfo.RankType == 4 then
            --祝仪
            ele3.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_6
            ele3.val.text =  cur_enter_build_data.roomSize <= 0 and "--" or cur_enter_build_data.roomSize
            ele4.name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_18
            if cur_enter_build_data.roomSize <= 0 then
                ele4.val.text = "--"
            else
                ele4.val.text = cur_enter_build_data.rankScore
            end
        end
    end

    self:UpdateReadyState(self.is_ready)     

    uiElemsBinder.roomsize_limit_name.text = i18NStr.BUILD_MAINPAGE_ROOMSIZE_NAME
    if matchInfo.limitRoomSize == nil or matchInfo.limitRoomSize == 0 then
        uiElemsBinder.roomsize_limit_txt.text = i18NStr.BUILD_MAINPAGE_ROOMSIZE_NOT_LIMIT
    else
        uiElemsBinder.roomsize_limit_txt.text = matchInfo.limitRoomSize
    end    
end

function M:OnClickMoreBtn()
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    local is_owner = my_user_id == cur_enter_build_data.ownerID
    local isAdmin = cur_enter_build_data.isAdmin or is_owner
    local matchInfo = cur_enter_build_data.matchInfo
    
    if isAdmin then
        UIHelper.ShowView(UIViewDef.TournamentCreate, function (match_info)
            self.matchModel:changeSelfCfg(match_info, cur_enter_build_data.matchID)
        end, matchInfo, false,cur_enter_build_data.matchID)
    else
        UIHelper.ShowView(UIViewDef.TournamentCreate,nil, matchInfo, true,cur_enter_build_data.matchID)
    end  
end

function M:OnClickClean()
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.BUILD_MANAGE_RESET_TIPS, function()
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:resetSelfMatch(cur_enter_build_data.matchID)
    end)
end

function M:OnClickReady()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:readySelfBuild(cur_enter_build_data.matchID, false)
  
end

function M:OnClickWait()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:readySelfBuild(cur_enter_build_data.matchID, true)
end

function M:OnClickDelete()
    local tip = i18NStr.TOURNAMENT_DELETE_CONFIRO
    CommonHelper.ShowConfirm(tip,function()
        --删除赛事
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:delSelfBuild(cur_enter_build_data.matchID)
    end)
end

function M:UpdateReadyState(is_ready)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.ready_btn:SetActive(not is_ready)
    uiElemsBinder.wait_btn:SetActive(is_ready)
    uiElemsBinder.end_btn:SetActive(false)
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if cur_enter_build_data ~= nil and not cur_enter_build_data.isCanReady then
        uiElemsBinder.ready_btn:SetActive(false)
        uiElemsBinder.end_btn:SetActive(not is_ready)
    end
end

function M:OnCancelMatchReady(flag)
    if flag then
        --重新进入服务器
        self.is_ready = false
        self:UpdateReadyState(self.is_ready)
    else
        --重进房间
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        if cur_enter_build_data then
            self.matchModel:enterSelfBuild(cur_enter_build_data.matchID)
        end
    end
end

function M:OnReadySelfBuild(data, req_data)
    self.is_ready = not req_data.isCancel
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if req_data.isCancel then
        cur_enter_build_data.startedSize = math.max(cur_enter_build_data.startedSize - 1,0)
    else
        cur_enter_build_data.startedSize = cur_enter_build_data.startedSize + 1
    end

    self:UpdateInfo()
    self:UpdateReadyState(self.is_ready)

    if self.close_win then
        self.ParentView:Close()
    end
end

function M:OnEnterSelfBuild()
    self:UpdateInfo()
end

function M:OnChangeSelfCfg()
  self:OnRefresh()
end

function M:OnResetSelfMatch()
    self.is_ready = false
    self:OnRefresh()
end

function M:OnSelfOnlineInfo(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.online_name.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_9 .. data.onlineSize
    uiElemsBinder.online_num_txt.text = data.startedSize
end

function M:OnCMDEnterRoom()
    self.is_ready = false
end

function M:OnEnterFriendRoomReady()

    if self.is_ready and self.matchModel.isKickout == false then
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:readySelfBuild(cur_enter_build_data.matchID, true)
        self.close_win = true
    else
        --并退出界面
        self.ParentView:Close()
    end
    self.matchModel.isKickout = false;
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    for idx = 1, 10 do
        uiElemsBinder.prefab_names[idx].text = i18NStr["BUILD_MAINPAGE_PREFAB_NAME_" .. idx] 
    end
    uiElemsBinder.math_end_tips.text = i18NStr.BUILD_MAINPAGE_GAME_OVER_TIPS
    uiElemsBinder.ready_txt.text = i18NStr["BUILD_MAINPAGE_PREFAB_NAME_11"] 
    uiElemsBinder.clean_txt.text = i18NStr.BUILD_MANAGE_PREFAB_NAME_3
end

return M
