--[[
    Copyright(c) HappyWoods
    Creator     : zzz
    Date        : 2024/12/02 17:27:18
    Comment: 
]]

local UIViewBase      = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView  = require "UIView/Common/SimpleListView"
local AILogLineChart  = require "UIView/AILogSheet/AILogLineChart"
local TimerTable      = require "Common/TimerTable"
local M               = class(UIViewBase)

local cache_vec3 = Vector3.New(0, 0, 0)
local Input      = csharp.Input

local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(1,1,1, 1),
}

local TabType = {
    Generalize = 1,--总体概览
    Personal   = 2,--个人数据
    Trend      = 3,--点数趋势
}

local GameShowResultType = {
    None      = 0,
    RongHe    = 1,
    ZiMo      = 2,
    TingPai   = 3,
    FangChong = 4,
}

local GameHePaiType = {
    None   = 0,
    LiZhi  = 1,
    MoTing = 2,
    FuLu   = 3,
}

local GameStateType = {
    None  = 0,
    LiZhi = 1,
    FuLu  = 2,
}

local redColor    = Color.New(242 / 255,115 / 255, 147 / 255, 1)
local yellowColor = Color.New(255 / 255,221 / 255, 51 / 255, 1)
local normalColor = Color.New(206 / 255,230 / 255, 242 / 255, 1)


function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.aIlogRankBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.aIlogRankShow)

    self.aIlogRankItemBinders = {}
    for index,item in pairs(self.aIlogRankBinder.itemList) do
        local binder = CommonHelper.GetUIElemBinder(item)
        table.insert(self.aIlogRankItemBinders,binder)
    end
    self.lineGroupBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.lineGroup)
    self.detailPanelBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.sheetDetailShow)
    self.bubbleBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.bubbleTrans.gameObject)
    self.curAILogLineChart = AILogLineChart.new(uiElemsBinder.aILogLineChart)
    self.detailListView = SimpleListView.new(self.detailPanelBinder.content, self.detailPanelBinder.detailItem, self.OnInitItem, self.OnUpdateItem, self)

    self.AILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.cur_tab_idx =  1
    self.pre_go  = uiElemsBinder.aIlogRankShowRoot
    self.isHideName = false
    self.aiLogResultInfo = nil
    self.curCheckPlayerData = nil
    self.lineChartDatas = nil
    self.isPlayLineAnimator = false
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.timerTable = nil
    self.selectUserId = nil
    self.isWithUser = true
    self.has_me = true
    self.player_count = 4
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    self.timerTable = TimerTable.new()
    self.aiLogResultInfo = self.AILogModel:GetMatchLogResultInfo()
    
    local playerDatas = self.aiLogResultInfo.players
    local clickData = nil
    local cal_player_count = 0
    for k,v in pairs(playerDatas or {}) do
        if v.userID == self.my_user_id then
            clickData = v
            break
        end
    end
    self.player_count = #playerDatas

    --是否是牌谱？
    if self.aiLogResultInfo.isWithUser == false then      
        self.isHideName = true
        self.isWithUser = false
        uiElemsBinder.notHideFlag:SetActive(not self.isHideName)
        uiElemsBinder.hideFlag:SetActive(self.isHideName)
        self.AILogModel:SetIsHideName(self.isHideName)
    end

    if clickData == nil then
        uiElemsBinder.tabs[2]:SetActive(false)
        self.has_me = false
        uiElemsBinder.shareBtn:SetActive(false)
    end
    self.selectUserId = self.my_user_id
    self.curCheckPlayerData = clickData
    self:OnRefershLeftShow()
    self:OnTabChange(TabType.Generalize)

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.analyzeBtn, self.OnClickAnalyze)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shareBtn, self.OnClickShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.hideBtn, self.OnClickHide)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.curAILogLineChart:UnLoadRes()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnTabChange(idx,pre_idx)
    if idx == TabType.Trend then
        if self:CheckDataNormal() then
            self.tabs:SetSelect(self.cur_tab_idx)
            CommonHelper.ShowTips(i18NStr.Initial_Point_Error)
            return
        end
    end

    self.cur_tab_idx = idx
    local uiElemsBinder = self.uiElemsBinder
    if self.pre_go then
        self.pre_go:SetActive(false)
    end
    local show_go = nil
    if idx == TabType.Generalize then
        show_go = uiElemsBinder.aIlogRankShowRoot
        self:OnSetRankDatas()
    end

    if idx == TabType.Personal then
        show_go = uiElemsBinder.detailPanelRoot
        self:OnShowDetailData()
    end

    if idx == TabType.Trend then
        show_go = uiElemsBinder.aILogLineChart
        self:OnLineChartDatas()
    end

    if show_go then
        show_go:SetActive(true)
        self.pre_go = show_go
    end
end

---需要所有玩家的初始点数一致，才能打开点数走势图
function M:CheckDataNormal()
    if self.aiLogResultInfo == nil or self.aiLogResultInfo.players == nil or self.aiLogResultInfo.players[1].startPoints == nil then
        return true
    end
    local isDiff = false
    local startPoint = self.aiLogResultInfo.players[1].startPoints
    for i,v in pairs(self.aiLogResultInfo.players) do
        if v.startPoints ~= startPoint then
            isDiff = true
            break
        end
    end
    return isDiff
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickAnalyze()

end

function M:OnClickShare()
      CommonHelper.GameFlowLog("match_summary_share_click")
      --先隐藏顶部按钮,然后缩放再截图
      local uiElemsBinder = self.uiElemsBinder
      uiElemsBinder.analyzeBtn:SetActive(false)
      uiElemsBinder.shareBtn:SetActive(false)
      uiElemsBinder.codeIn:SetActive(true)
      self.timerTable:Append(function()
          GameModules.UIMgr:HideClickEffect()
          local texture = csharp.ScreenCaptureComp.CaptureWithCamera(self.uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
          UIHelper.ShowView(UIViewDef.AILogShareScreen,texture)
          if self.has_me then
             uiElemsBinder.shareBtn:SetActive(true)
          end
          uiElemsBinder.codeIn:SetActive(false)
      end, 0.005, 1)
end

function M:OnClickHide()

    if not self.isWithUser then
        return
    end

    local uiElemsBinder = self.uiElemsBinder
    self.isHideName = not self.isHideName
    uiElemsBinder.notHideFlag:SetActive(not self.isHideName)
    uiElemsBinder.hideFlag:SetActive(self.isHideName)
    self.AILogModel:SetIsHideName(self.isHideName)
    if self.cur_tab_idx == TabType.Generalize then
        self:OnSetRankDatas()
    end

    if self.cur_tab_idx == TabType.Personal then
        self:OnShowDetailData()
    end

    if self.cur_tab_idx == TabType.Trend then
        self:OnLineChartDatas()
    end
end


function M:OnClickHead(go,data)
    local hideName = self:GetHideName(data) 
    if not self.isHideName then
        hideName = nil
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID,nil,hideName)
end

function M:GetHideName(data,index)
    local name_str
    if self.isHideName then
        local myUiserId = self.playerModel:GetUserID()
        if myUiserId == data.userID then
            name_str = i18NStr.GUIDE_STYLE_TITLE_2
        else
            local index = data.position + 1
            name_str = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, index)
        end
    else
        name_str = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Log,data) 
    end
    return name_str
end

function M:GetDealerGameShowType(data)
    local playerGameShowType = GameShowResultType.None
    if data.isExistTing then
        playerGameShowType = GameShowResultType.TingPai
    end
    if data.userGameEndType == 1 then
        playerGameShowType = GameShowResultType.RongHe
    elseif data.userGameEndType == 2 then
        playerGameShowType = GameShowResultType.ZiMo
    elseif data.userGameEndType == 3 then
        playerGameShowType = GameShowResultType.FangChong
    end
    return playerGameShowType
end

function M:GetDealerHePaiType(data,gameShowType)
    if gameShowType == GameShowResultType.FangChong or gameShowType == GameShowResultType.None then
        return GameHePaiType.None
    end
    local playerGameHePaiType = GameHePaiType.None
    if data.isExistLiZhi then
        playerGameHePaiType = GameHePaiType.LiZhi
    elseif data.fuLouCount >= 1 then
        playerGameHePaiType = GameHePaiType.FuLu
    elseif data.isExistTing then
        playerGameHePaiType = GameHePaiType.MoTing
    end
    return playerGameHePaiType
end

function M:GetDealerState(data)
    local playerGameStateType = GameStateType.None
    if data.isExistLiZhi then
        playerGameStateType = GameStateType.LiZhi
    end
    if data.fuLouCount and data.fuLouCount > 0 then
        playerGameStateType = GameStateType.FuLu
    end
    return playerGameStateType
end

function M:GetDetailName(quanFeng,changCi,benChangNum)
    local roundIdx = GameHelper.GetRoundIdx(quanFeng, changCi)
    local finalName = ""
    if roundIdx <= 4 then
        finalName = string.format(i18NStr.ai_study_overview_title1_table_winning_east,roundIdx)
    elseif roundIdx <= 8 then
        finalName = string.format(i18NStr.ai_study_overview_title1_table_winning_south,roundIdx - 4)
    elseif roundIdx <= 12 then
        finalName = string.format(i18NStr.ai_study_overview_title1_table_winning_west,roundIdx - 8)
    elseif roundIdx <= 16 then
        finalName = string.format(i18NStr.ai_study_overview_title1_table_winning_north,roundIdx - 12)
    end
    if benChangNum then
        finalName = finalName .. "-" .. benChangNum
    end
    return finalName
end

function M:GetDealerUserName(dealerUserID)
    for i,playerData in pairs(self.aiLogResultInfo.players) do
        if playerData.userID == dealerUserID then
            local name = self:GetHideName(playerData)
            return name
        end
    end
    return ""
end


function M:GetDealerIsLiuJu(data)
    local gameEndType = data.gameEndType
    if gameEndType == 2 or gameEndType == 3 or gameEndType == 4 or gameEndType == 5 or gameEndType == 6 or gameEndType == 7  or gameEndType == 11 then
        return true
    end
    return false
end

function M:GetDealerUserName(dealerUserID)
    for i,playerData in pairs(self.aiLogResultInfo.players) do
        if playerData.userID == dealerUserID then
            local name = self:GetHideName(playerData)
            return name
        end
    end
    return ""
end

function M:GetDealerGameShowTypeName(playerGameShowType)
    if playerGameShowType == GameShowResultType.None then
        return "-"
    elseif playerGameShowType == GameShowResultType.TingPai then
        return i18NStr.ai_study_overview_title1_table_tenpai
    elseif playerGameShowType == GameShowResultType.RongHe then
        return i18NStr.ai_study_overview_title1_table_ron
    elseif playerGameShowType == GameShowResultType.ZiMo then
        return i18NStr.ai_study_overview_title1_table_Tsumo
    elseif playerGameShowType == GameShowResultType.FangChong then
        return i18NStr.ai_study_overview_title1_table_deal_in
    end
end

function M:GetDealerHePaiTypeName(playerGameHePaiType,gameShowType)
    if gameShowType == GameShowResultType.None or gameShowType == GameShowResultType.FangChong or playerGameHePaiType == GameHePaiType.None then
        return "-"
    end
    if playerGameHePaiType == GameHePaiType.LiZhi then
        return i18NStr.ai_study_overview_title1_table_riichi
    elseif playerGameHePaiType == GameHePaiType.MoTing then
        return i18NStr.ai_study_overview_title1_table_dama
    elseif playerGameHePaiType == GameHePaiType.FuLu then
        return i18NStr.ai_study_overview_title1_table_fuuro
    end
end

function M:GetDealerStateTypeName(data,playerGameStateType)
    if playerGameStateType == GameStateType.None then
        return "-"
    elseif playerGameStateType == GameStateType.LiZhi then
        return i18NStr.ai_study_overview_title1_table_riichi
    elseif playerGameStateType == GameStateType.FuLu then
        return string.format(i18NStr.ai_study_overview_title1_table_fuurotimes,data.fuLouCount)
    end
end

function M:GetBarChartName(roundIdx,benChangNum)
    local finalName = ""
    if roundIdx == 1 then
        if benChangNum > 0 then
            finalName = 1
        else
            finalName = string.format(i18NStr.ai_study_overview_title1_table_winning_east,1)
        end
    elseif roundIdx == 2 then
        finalName = 2
    elseif roundIdx == 3 then
        finalName = 3
    elseif roundIdx == 4 then
        finalName = 4
    elseif roundIdx == 5 then
        if benChangNum > 0 then
            finalName = 1
        else
            finalName = string.format(i18NStr.ai_study_overview_title1_table_winning_south,1)
        end
    elseif roundIdx == 6 then
        finalName = 2
    elseif roundIdx == 7 then
        finalName = 3
    elseif roundIdx == 8 then
        finalName = 4
    elseif roundIdx == 9 then
        if benChangNum > 0 then
            finalName = 1
        else
            finalName = string.format(i18NStr.ai_study_overview_title1_table_winning_west,1)
        end
    elseif roundIdx == 10 then
        finalName = 2
    elseif roundIdx == 11 then
        finalName = 3
    elseif roundIdx == 12 then
        finalName = 4
    elseif roundIdx == 13 then
        if benChangNum > 0 then
            finalName = 1
        else
            finalName = string.format(i18NStr.ai_study_overview_title1_table_winning_north,1)
        end
    elseif roundIdx == 14 then
        finalName = 2
    elseif roundIdx == 15 then
        finalName = 3
    elseif roundIdx == 16 then
        finalName = 4
    end
    if benChangNum and benChangNum > 0 then
        finalName = finalName .. "-" .. benChangNum
    end
    return finalName
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.stateText.text = data.state
    elemsBinder.allPointText.text = data.leiJiDianShu
    if data.dianBangNum and data.dianBangNum == 0 then
        elemsBinder.dianBangText.text = "-"
        elemsBinder.dianBangText.color = normalColor
    else
        elemsBinder.dianBangText.text = string.format("%s",data.dianBangNum)
        elemsBinder.dianBangText.color = data.dianBangNum > 0 and yellowColor or redColor
    end
    elemsBinder.hePaiTypeText.text = data.gameHePaiType
    elemsBinder.fianlText.text = data.gameShowType
    elemsBinder.liuJuFlag:SetActive(data.isLiuJu)
    elemsBinder.notLiujuFlag:SetActive(not data.isLiuJu)
    elemsBinder.qinJiaText.text = data.name
    elemsBinder.duiJuText.text = data.duijuName
end


function M:OnRefershLeftShow()
    local uiElemsBinder = self.uiElemsBinder
    local aiLogResultInfo = self.aiLogResultInfo
    uiElemsBinder.liuJuText.text = string.format(i18NStr.ai_study_overview_title1_ryuukyoku..": %s",aiLogResultInfo.liuJuCount)
    uiElemsBinder.totleRaceText.text = string.format(i18NStr.ai_study_overview_title1_total_rounds..": %s",aiLogResultInfo.gameCount)
    local format_str = "%s - %s - %s"

    local playerTypeName
    local stageName
    if aiLogResultInfo.gamePlay == EnumDefine.GamePlayType.Rank then
        playerTypeName = i18NStr.LOG_VIEW_TAB_NAME_2
        stageName = i18NStr["MATCHING_VIEW_STATE_TYPE_" .. aiLogResultInfo.stageType]
    elseif aiLogResultInfo.gamePlay == EnumDefine.GamePlayType.Match then
        playerTypeName = i18NStr.LOG_VIEW_TAB_NAME_7
        stageName = i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR
    elseif aiLogResultInfo.gamePlay == EnumDefine.GamePlayType.Friend then
        playerTypeName = i18NStr.LOG_VIEW_TAB_NAME_4
        stageName = i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR
    end

    local roundName
    if aiLogResultInfo.round == 1 then
        roundName = i18NStr.RULE_ROUND_1
    elseif aiLogResultInfo.round == 2 then
        roundName = i18NStr.RULE_ROUND_2
    elseif aiLogResultInfo.round == 3 then
        roundName = i18NStr.ONE_ROUND_ENTRANCE
    end

    local title_name = string.format(format_str,playerTypeName, stageName, roundName)
    uiElemsBinder.titleText.text = title_name
end

function M:OnShowDetailData()
    local uiElemsBinder = self.uiElemsBinder
    local playerData = self.curCheckPlayerData

    local playerData = playerData
    local detailDatas = {}
        for i,data in pairs(playerData.handList) do
        local gameShowType = self:GetDealerGameShowType(data)
        local hePaiType = self:GetDealerHePaiType(data,gameShowType)
        local playerState = self:GetDealerState(data)
        local lizhiExraPoint = data.isExistLiZhi and 1000 or 0
        local detailData = {}
        detailData.duijuName = self:GetDetailName(data.quanFeng, data.changCi ,data.benChangNum)
        detailData.name = self:GetDealerUserName(data.dealerUserID)
        detailData.isLiuJu = self:GetDealerIsLiuJu(data)
        detailData.gameShowType = self:GetDealerGameShowTypeName(gameShowType)
        detailData.gameHePaiType = self:GetDealerHePaiTypeName(hePaiType,gameShowType)
        detailData.dianBangNum = data.endPoints - data.startPoints + lizhiExraPoint
        detailData.leiJiDianShu = data.endPoints
        detailData.state =  self:GetDealerStateTypeName(data,playerState)
        table.insert(detailDatas,detailData)
    end
    self.detailListView:UpdateListData(detailDatas)

    self.detailPanelBinder.playerNameText.text = self:GetHideName(playerData)
    if self.detailPanelBinder.tagInconTrans then
        if playerData.userTag and playerData.userTag > 0 then
            self.detailPanelBinder.tagInconTrans:SetActive(true)
            self.detailPanelBinder.tagIncon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalNewInfo", "name_icon_"..playerData.userTag)
        else
            self.detailPanelBinder.tagInconTrans:SetActive(false)
        end
    end

    local roomScore = ""
    if playerData.roomScore >= 0 then
        roomScore = string.format("+ %.1f",playerData.roomScore / 10)
    else
        roomScore = string.format("- %.1f",math.abs(playerData.roomScore / 10))
    end
    self.detailPanelBinder.fianlPointText.text = playerData.endPoints .. " (" .. roomScore ..")"
    self.detailPanelBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AILogSheet", "center_group_rank_"..playerData.rank)
    self.detailPanelBinder.rankIcon:SetNativeSize()
    self.detailPanelBinder.headImg.sprite = UIHelper.LoadHeadSimple(playerData.roleID, playerData.skinID,playerData.model, self.uiResLoaderCmptCache)
    UITools.RemoveSelfClickHandle(self,self.detailPanelBinder.headClick)
    UITools.AddSelfClickHandle(self, self.detailPanelBinder.headClick, self.OnClickHead, playerData)
    CommonHelper.SetAvatarFrame(playerData.profileFrameId,self.detailPanelBinder.frame)
end


function M:OnSetRankDatas()

    local playerDatas = self.aiLogResultInfo.players
    table.sort(playerDatas,function(a, b)
        return a.rank  <  b.rank
    end)

    for i,itemBinder in pairs(self.aIlogRankItemBinders) do
        local playerData = playerDatas[i]
        if playerData then
            itemBinder.go:SetActive(true)
            itemBinder.curBg:SetActive(self.selectUserId == playerData.userID)
            itemBinder.checkBtn:SetActive(false)
            UIHelper.LoadRankedIcon(itemBinder.rankTitleIcon,playerData.stageLevel, self.player_count,self.uiResLoaderCmptCache)
            itemBinder.headImg.sprite = UIHelper.LoadHeadSimple(playerData.roleID, playerData.skinID,playerData.model, self.uiResLoaderCmptCache)
            CommonHelper.SetAvatarFrame(playerData.profileFrameId,itemBinder.frame)
            itemBinder.playerNameText.text = self:GetHideName(playerData)
            UIHelper.SetCommNameTagShow(itemBinder.commNameShow,self.uiResLoaderCmptCache,self:GetHideName(playerData),playerData.userTag,EnumDefine.NameTagLayoutType.Left)
            itemBinder.finalSource.text = playerData.endPoints
            itemBinder.lizhiNumText.text = playerData.liZhiCount .." / ".. playerData.tingCount
            itemBinder.hePaiNumText.text = string.format("%s / %s",playerData.ziMoCount,playerData.chiHuCount)
            itemBinder.fangChongNumText.text = playerData.chongCount
            UITools.RemoveSelfClickHandle(self,itemBinder.headClick)
            UITools.AddSelfClickHandle(self, itemBinder.headClick, self.OnClickHead, playerData)
        else
            itemBinder.go:SetActive(false)
        end
    end
end

function M:SetBubblePos(playerValueList)

    --4人/3人
    if #self.aiLogResultInfo.players >= 4 then
        self.bubbleBinder.bgrtf.sizeDelta = Vector3.New(304,286,0)
    else
        self.bubbleBinder.bgrtf.sizeDelta = Vector3.New(304,216,0)
    end

    local mousePos = Input.mousePosition
    local curMousePos = self.uiCamera:ScreenToWorldPoint(cache_vec3:Set(mousePos.x, mousePos.y, 0)) --mousePos
    local localPos = self.uiElemsBinder.bubbleTrans.parent:InverseTransformPoint(curMousePos)
    --默认显示到右边，右边显示不下就显示左边
    if localPos.x > 758 then
        localPos.x = 758
    end
    if localPos.x < 0 then
        localPos.x = 0
    end
    if localPos.y > 460 then
        localPos.y = 460
    end
    if localPos.y < 0 then
        localPos.y = 0
    end
    self.uiElemsBinder.bubbleTrans.anchoredPosition = cache_vec3:Set(localPos.x,localPos.y,0)
    UIViewHelper.UpdateRenderOrder(self.uiElemsBinder.bubbleLayout.gameObject, self.viewOrder + 20)

    for i,textCmp in pairs(self.bubbleBinder.valueTextList) do
        textCmp.text = playerValueList[i]
    end
    for index,textCmp in pairs(self.bubbleBinder.playerNameList) do
        local playerDatas = self.aiLogResultInfo.players
        local clickData = playerDatas[index]
        if clickData then
            textCmp.text = self:GetHideName(clickData)
        else
            textCmp.text = ""
        end
    end

    for index,imgCmp in pairs(self.bubbleBinder.headImgList) do
        local playerDatas = self.aiLogResultInfo.players
        local playerData = playerDatas[index]
        if playerData then
            imgCmp.sprite = UIHelper.LoadHeadSimple(playerData.roleID, playerData.skinID,playerData.model, self.uiResLoaderCmptCache)
            self.bubbleBinder.frames[index]:SetActive(true)
        else
            imgCmp.gameObject:SetActive(false)
            self.bubbleBinder.frames[index]:SetActive(false)
        end
    end

    

end


function M:OnLineChartDatas()
    self.curAILogLineChart:SetPointEvent(
            function(data)
                self.uiElemsBinder.bubbleTrans.gameObject:SetActive(true)
                self:SetBubblePos(data.playerValueList)
            end,
            function(data)
                self.uiElemsBinder.bubbleTrans.gameObject:SetActive(false)
            end
    )

    if nil == self.lineChartDatas then
        self.isPlayLineAnimator = true
        self.lineChartDatas = {}
        local playerDataMap = {}
        local playerBenChangMap = {}
        for i,playerData in pairs(self.aiLogResultInfo.players) do
            for index,v in pairs(playerData.handList) do
                local handInfoData = v
                local roundIdx = GameHelper.GetRoundIdx(handInfoData.quanFeng, handInfoData.changCi)
                if playerDataMap[index] == nil then
                    playerDataMap[index] = {}
                end
                if playerBenChangMap[index] == nil then
                    local handData = {}
                    handData.roundIdx = roundIdx
                    handData.benChangNum = handInfoData.benChangNum
                    playerBenChangMap[index] = handData
                end
                playerDataMap[index][playerData.rank] = handInfoData.endPoints
            end
        end
        for index,dataMap in pairs(playerDataMap) do
            local changciInfo = playerBenChangMap[index]
            local lineData = {}
            lineData.playerValueList = dataMap
            lineData.name = self:GetBarChartName(changciInfo.roundIdx,changciInfo.benChangNum)
            table.insert(self.lineChartDatas,lineData)
        end

        table.sort(self.aiLogResultInfo.players,function(a, b)
            return a.rank < b.rank
        end)
    end
    self:RefershLineDetailName()
    local orignPoint
    if self.aiLogResultInfo and self.aiLogResultInfo.players and self.aiLogResultInfo.players[1] then
        orignPoint = self.aiLogResultInfo.players[1].startPoints
    end
    self.curAILogLineChart:UpdateDatas(self.lineChartDatas,self.viewOrder,self.isPlayLineAnimator,self.player_count,orignPoint)
    self.isPlayLineAnimator = false
end

function M:RefershLineDetailName()
    --设置头像
    for i,go in pairs(self.lineGroupBinder.itemList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        ---@type AIPaiPuAnalysisPlayerData
        local data = self.aiLogResultInfo.players[i]
        if data then
            go:SetActive(true)
            binder.headImg.sprite = UIHelper.LoadHeadSimple(data.roleID,data.skinID,data.model, self.uiResLoaderCmptCache)
            binder.nameText.text = self:GetHideName(data)
            UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,self:GetHideName(data),data.userTag,EnumDefine.NameTagLayoutType.Mid)
            CommonHelper.SetAvatarFrame(data.profileFrameId,binder.frame.transform)
            UITools.RemoveSelfClickHandle(self,binder.headClick)
            UITools.AddSelfClickHandle(self, binder.headClick, self.OnClickHead, data)
        else
            go:SetActive(false)
        end
  
    end
end


--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.analyzeTxt.text = i18NStr.ai_study_overview_detailed_analysis
    uiElemsBinder.giftText.text = i18NStr.ai_study_share_btn
    self.tabs:UpdateName({i18NStr.ai_study_overview_title1,i18NStr.ai_study_summary_individual_data,i18NStr.ai_study_overview_title3})
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)

    --page1 
    local aIlogRankBinder = self.aIlogRankBinder
    aIlogRankBinder.fangChongText.text = i18NStr.ai_study_overview_title1_table_deal_in
    aIlogRankBinder.hePaiText.text = i18NStr.ai_study_overview_title1_table_tsumoron
    aIlogRankBinder.liZhiText.text = i18NStr.ai_study_overview_title1_table_riichitenpai_2
    aIlogRankBinder.finalSoureText.text = i18NStr.ai_study_overview_title1_table_final_result
    aIlogRankBinder.duanWeiText.text = i18NStr.RANK_SEGMENT
    aIlogRankBinder.playerText.text = i18NStr.REPLAY_VIEW_HIDE_NAME

    --page2
    local detailPanelBinder = self.detailPanelBinder
    detailPanelBinder.stateText.text = i18NStr.ai_study_overview_title1_table_winning_status
    detailPanelBinder.allPointText.text = i18NStr.ai_study_overview_title1_table_winning_total_points
    detailPanelBinder.dianBangText.text = i18NStr.ai_study_overview_title1_table_winning_point
    detailPanelBinder.hePaiTypeText.text = i18NStr.ai_study_overview_title1_table_winning_method
    detailPanelBinder.fianlText.text = i18NStr.ai_study_overview_title1_table_result
    detailPanelBinder.liujuText.text = i18NStr.ai_study_overview_title1_table_ryuukyoku
    detailPanelBinder.qinJiaText.text = i18NStr.ai_study_overview_title1_table_parent
    detailPanelBinder.duiJuText.text = i18NStr.ai_study_overview_title1_table_round
    detailPanelBinder.fianlText2.text = i18NStr.ai_study_overview_title1_table_final_result

    --page3

end


return M
