--[[
    %@des
]]
local AILogBarChart = require "UIView/AILogSheet/AILogBarChart"
local AILogLineChart = require "UIView/AILogSheet/AILogLineChart"
local SimpleListView = require "UIView/Common/SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local TimerTable = require "Common/TimerTable"
local DoTweenTable = require "Common/DOTweenTable"
local DOTween    = csharp.DOTween
local UIViewBase = require "Modules/UIView/UIViewBase"
local Input = csharp.Input
local cache_vec3 = Vector3.New(0, 0, 0)
local redColor = Color.New(242 / 255,115 / 255, 147 / 255, 1)
local yellowColor = Color.New(255 / 255,221 / 255, 51 / 255, 1)
local normalColor = Color.New(206 / 255,230 / 255, 242 / 255, 1)
local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(55/255,105/255,147/255,1),
}


local M = class(UIViewBase)
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class AILogSheetViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field aILogBarChart UnityEngine.GameObject
function M:OnBindVariable()
    ---@type AILogSheetViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.banner_count = 3
    self.banner_idx = 1

    self.curAILogBarChart = AILogBarChart.new(self.uiElemsBinder.aILogBarChart)

    self.curAILogLineChart = AILogLineChart.new(self.uiElemsBinder.aILogLineChart)

    self.UICmera = GameModules.UIMgr:GetCamera()

    self.lineGroupBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.lineGroup)
    self.aIlogRankBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.aIlogRankShow)
    self.detailPanelBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.sheetDetailShow)
    self.bubbleBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.bubbleTrans.gameObject)
    self.animRoot2Binder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.animRoot2)
    self.tabList = MultiToggleComp.new(self.uiElemsBinder.tabList, 1, tab_clolors, self.OnTabChange, self)
    ---@type AIPaiPuAnalysisOverviewData
    self.aiLogResultInfo = nil
    ---@type AILogModel
    self.AILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.detailListView = SimpleListView.new(self.detailPanelBinder.content, self.detailPanelBinder.detailItem, self.OnInitItem, self.OnUpdateItem, self)

    self.uiCamera = GameModules.UIMgr:GetCamera()
end



function M:OnShow(selectUserId,isNotPlayAnimator)
    self.moveTime = 0.4
    self.scaleTime = 0.3
    self.detalTime = 2
    --local aiPaiPuUsers = self.AILogModel:GetCurAIPaiPuUsers()
    --local isAnalyzed = aiPaiPuUsers and aiPaiPuUsers[selectUserId]
    local isNotPlay = isNotPlayAnimator
    local animatorStr = isNotPlay and "AILogSheetPanel_Base" or "AILogSheetPanel_Play"
    self.notShowButtle = false
    self.uiElemsBinder.animator:Play(animatorStr, 0, 0)
    self.timerTable = TimerTable.new()
    self.selectUserId = selectUserId
    self.aiLogResultInfo = self.AILogModel:GetAILogResultInfo()
    self.isHideName = self.AILogModel:GetIsHideName()
    self.isPlayVideo = not isNotPlay
    self:OnShowPage()

    self.uiCamera.allowMSAA = true
    Event.Brocast(InternalEvt.refersh_paipu_list)
    self.isNotPlayAnimator = isNotPlay
    self:PlayHeadRootMove(isNotPlay)

    local shareAct = self.activityModel:GetActivityData(EnumDefine.ActivityType.AIAnalyze)
    if shareAct then
        self.activityModel:commonInfo(353001)

        local is_active = CommonHelper.GetLocalNewTagShow("act_ailog_val",1)
        if is_active then
            CommonHelper.SetLocalNewTagState("act_ailog_val",1)            
            self.activityModel:activityList()
        end
    end
end

function M:PlayHeadRootMove(isNotPlayAnimator)
    if isNotPlayAnimator then
        self.uiElemsBinder.headRoot.transform.parent = self.uiElemsBinder.headRootTrans.transform
        local pos = self.uiElemsBinder.headPos.transform.position
        self.uiElemsBinder.headRoot.gameObject.transform.position = pos
        self.uiElemsBinder.headRoot.gameObject.transform.localScale = Vector3.New(1, 1, 1)
    else
        SoundManager.Play("musicgame_AP", SoundType.UIBg)
        self.timerTable:Append(function()
            self.uiElemsBinder.headRoot.transform.parent = self.uiElemsBinder.headRootTrans.transform
            local pos = self.uiElemsBinder.headPos.transform.position
            local seq = DOTween.Sequence()
            local act1 = self.uiElemsBinder.headRoot.gameObject.transform:DOMove(pos,self.moveTime):SetEase(csharp.Ease.OutQuad)
            local act2 = self.uiElemsBinder.headRoot.gameObject.transform:DOScale(cache_vec3:Set(1, 1, 1), self.scaleTime):SetEase(csharp.Ease.OutQuad)
            seq:Append(act1)
            seq:Join(act2)
        end,self.detalTime,1)
    end

end

function M:PlayHeadRootMoveTest()
    self.moveTime = 0.6
    self.scaleTime = 0.4
    self.detalTime = 2.5
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.detailPanelBinder.backBtn, self.OnClickBackBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.hideBtn, self.OnClickHideBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.analyzeBtn, self.OnClickAnalyzeBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shareBtn, self.OnClickShareBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bubble, self.OnClickBubble)

    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTips,1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn2, self.OnClickTips,2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn3, self.OnClickTips,3)
    self.aIlogRankItemBinders = {}
    for index,item in pairs(self.aIlogRankBinder.itemList) do
        local binder = CommonHelper.GetUIElemBinder(item)
        UITools.AddSelfClickHandle(self, binder.checkBtn, self.OnClickPlayer,index)
        table.insert(self.aIlogRankItemBinders,binder)
    end
    local drag_start_pos
    csharp.EventHandlerComp.GetOrAdd(uiElemsBinder.bannerBtn).onBeginDrag = function(comp, eventData)
        drag_start_pos = eventData.position
    end
    csharp.EventHandlerComp.GetOrAdd(uiElemsBinder.bannerBtn).onEndDrag = function(comp, eventData)
        local delta_pos = eventData.position - drag_start_pos
        if self.banner_count > 1 then
            self:ChangeActivityBanner(delta_pos.x < 0)
        end
    end
   --[[ csharp.EventHandlerComp.GetOrAdd(uiElemsBinder.bannerBtn).onPointerUp = function(comp, eventData)
        if not eventData.dragging then
            if self.banner_count >= 1 then
                self:OnShowPage(self.banner_idx)
            end
        end
    end]]
    Event.AddSelfListener(self, NetEvt.commonInfo, self.OnShareActInfo)
    Event.AddSelfListener(self, NetEvt.commonReceiveAward, self.OnShareActReceiveAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:ChangeActivityBanner(forward)
    if forward then
        self.banner_idx = self.banner_idx + 1
        if self.banner_idx > self.banner_count then
            self.banner_idx = 1
        end
    else
        self.banner_idx = self.banner_idx - 1
        if self.banner_idx < 1 then
            self.banner_idx = self.banner_count
        end
    end
    self:OnShowPage(self.banner_idx, not forward)
end


function M:OnShowPage()
    self.tabList:SetSelect(self.banner_idx)
    self:RefershHideBtnState()
    self:ResetPlayerIndex()
    self:RefershStartImgList()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.normalPanel:SetActive(true)
    uiElemsBinder.detailPanel:SetActive(false)
    uiElemsBinder.aIlogRankShow:SetActive(self.banner_idx == 1)
    uiElemsBinder.aILogBarChart:SetActive(self.banner_idx == 2)
    uiElemsBinder.aILogLineChart:SetActive(self.banner_idx == 3)
    if self.banner_idx == 1 then
        self:OnSetRankDatas()
    elseif self.banner_idx == 2 then
        self:OnBarChartDatas()
    elseif self.banner_idx == 3 then
        self:OnLineChartDatas()
    end

    --self:OnRefershDot()
    self:OnRefershLeftShow()
end

function M:ResetPlayerIndex()
    self.playerIdMap = {}
    for i,v in pairs(self.aiLogResultInfo.players) do
        self.playerIdMap[v.userID] = i
    end
end

function M:OnTabChange(idx, pre_select_idx)
    self.banner_idx = idx
    self:OnShowPage(self.banner_idx)
end


function M:GetPlayerIndex(userID)
    return self.playerIdMap[userID]
end

function M:OnShowDetailData()
    self.isShowDetails = true
    local playerData = self.curCheckPlayerData
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.normalPanel:SetActive(false)
    uiElemsBinder.detailPanel:SetActive(true)
    ---@type AIPaiPuAnalysisPlayerData
    local playerData = playerData
    local detailDatas = {}
    ---@type AIPaiPuAnalysisHandInfoData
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

local GameShowResultType = {}
GameShowResultType.None = 0
GameShowResultType.RongHe = 1
GameShowResultType.ZiMo = 2
GameShowResultType.TingPai = 3
GameShowResultType.FangChong = 4

local GameHePaiType = {}
GameHePaiType.None = 0
GameHePaiType.LiZhi = 1
GameHePaiType.MoTing = 2
GameHePaiType.FuLu = 3

local GameStateType = {}
GameStateType.None = 0
GameStateType.LiZhi = 1
GameStateType.FuLu = 2

---@param data AIPaiPuAnalysisHandInfoData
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

---@param data AIPaiPuAnalysisHandInfoData
function M:GetDealerStateTypeName(data,playerGameStateType)
    if playerGameStateType == GameStateType.None then
        return "-"
    elseif playerGameStateType == GameStateType.LiZhi then
        return i18NStr.ai_study_overview_title1_table_riichi
    elseif playerGameStateType == GameStateType.FuLu then
        return string.format(i18NStr.ai_study_overview_title1_table_fuurotimes,data.fuLouCount)
    end
end

---@param data AIPaiPuAnalysisHandInfoData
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

---@param data AIPaiPuAnalysisHandInfoData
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

---@param data AIPaiPuAnalysisHandInfoData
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

---@param data AIPaiPuAnalysisHandInfoData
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

function M:OnRefershDot()
    for i,v in pairs(self.uiElemsBinder.dots) do
        v:SetActive(self.banner_idx == i)
    end
end


function M:OnRefershLeftShow()
    local aiLogResultInfo = self.aiLogResultInfo
    local yizhishouTextStr = "<color=#55FF00>%s</color>/%s"
    local yiwenshouTextStr = "<color=#FFDD33>%s</color>/%s"
    self.uiElemsBinder.yiwenshouText.text = string.format(yiwenshouTextStr,aiLogResultInfo.aiNotSameNum,(aiLogResultInfo.aiNotSameNum + aiLogResultInfo.aiSameNum))
    self.uiElemsBinder.yizhishouText.text = string.format(yizhishouTextStr,aiLogResultInfo.aiSameNum,(aiLogResultInfo.aiNotSameNum + aiLogResultInfo.aiSameNum))
    local fenmu = aiLogResultInfo.aiNotSameNum + aiLogResultInfo.aiSameNum
    local aiSameOrignValue
    if fenmu == 0 then
        aiSameOrignValue = 0
    else
        aiSameOrignValue = (aiLogResultInfo.aiSameNum / fenmu) * 100
    end
    local aiSameValue = self:GetPreciseDecimalRound(aiSameOrignValue) .. "%"
    self.uiElemsBinder.yizhilvText.text = aiSameValue
    self.uiElemsBinder.liuJuText.text = string.format(i18NStr.ai_study_overview_title1_ryuukyoku..": %s",aiLogResultInfo.liuJuCount)
    self.uiElemsBinder.totleRaceText.text = string.format(i18NStr.ai_study_overview_title1_total_rounds..": %s",aiLogResultInfo.gameCount)

    if aiLogResultInfo.gamePlay == EnumDefine.GamePlayType.AIChallenge then
        self.uiElemsBinder.titleText.text = i18NStr["ai_study_challenge"]

    elseif aiLogResultInfo.gamePlay == EnumDefine.GamePlayType.Friend then
        local game_name = i18NStr.FRIEND_ROOM_TITLE
        local count = i18NStr["MATCHING_VIEW_PLYAER_"..aiLogResultInfo.playerCount]
        local round_name = i18NStr["RULE_ROUND_" .. aiLogResultInfo.round]
        self.uiElemsBinder.titleText.text = string.format("%s-%s-%s",game_name,count,round_name)
    elseif aiLogResultInfo.gamePlay == EnumDefine.GamePlayType.MahjongStudy then
        local count = i18NStr["MATCHING_VIEW_PLYAER_"..aiLogResultInfo.playerCount]
        local diff_level = {
            [1] = i18NStr.ai_study_academy_training_easy,
            [2] = i18NStr.ai_study_academy_training_normal,
            [3] = i18NStr.ai_study_academy_training_hard
        }
        local game_name = i18NStr.ai_study_academy_training
        local round_name = i18NStr["RULE_ROUND_" .. aiLogResultInfo.round]
        local str = LocalizationUtil.GetLanguage() == LanguageType.English and "%s- %s %s" or "%s-%s%s"
        local gameName = string.format(str,count,round_name,game_name)
        self.uiElemsBinder.titleText.text = gameName
    else
        local isRank = aiLogResultInfo.gamePlay == EnumDefine.GamePlayType.Rank
        local format_str = "%s -%s- %s"
        local shing_name = aiLogResultInfo.playerCount == 4 and  i18NStr.SHINING_LADDER_4p or   i18NStr.SHINING_LADDER_3p
        local stageName = isRank and i18NStr["MATCHING_VIEW_STATE_TYPE_" .. aiLogResultInfo.stageType] or shing_name
        local playerTypeName = isRank and i18NStr.LOG_VIEW_TAB_NAME_2 or i18NStr.ai_study_ctounament_type
        local roundName = i18NStr["RULE_ROUND_" .. aiLogResultInfo.round]
        local title_name = string.format(format_str,playerTypeName, stageName, roundName)
        self.uiElemsBinder.titleText.text = title_name
    end

    ---@type AIPaiPuAnalysisPlayerData
    local anyPlayerData
    for i,playerData in pairs(aiLogResultInfo.players) do
        if self.selectUserId == playerData.userID then
            anyPlayerData = playerData
            break
        end
    end
    self.uiElemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(anyPlayerData.roleID, anyPlayerData.skinID,anyPlayerData.model, self.uiResLoaderCmptCache)
    self.animRoot2Binder.headImg.sprite = UIHelper.LoadHeadSimple(anyPlayerData.roleID, anyPlayerData.skinID,anyPlayerData.model, self.uiResLoaderCmptCache)
    --[[local aiStarNum = aiLogResultInfo.aiStar
    for i,starImg in pairs(self.uiElemsBinder.startImgList) do
        if i == 1 then
            if aiStarNum <= 1 then

            end

        end
    end]]
end

function M:OnSetRankDatas()
    if self.isShowDetails then
        self:OnShowDetailData()
        return
    end
    --self.aiLogResultInfo.userID
    local playerDatas = self.aiLogResultInfo.players
    table.sort(playerDatas,function(a, b)
        return a.rank  <  b.rank
    end)
    for i,itemBinder in pairs(self.aIlogRankItemBinders) do
        local playerData = playerDatas[i]
        if playerData == nil then
            itemBinder.go:SetActive(false)
        else
            itemBinder.go:SetActive(true)
            itemBinder.curBg:SetActive(self.selectUserId == playerData.userID)
            UIHelper.LoadRankedIcon(itemBinder.commRankIconStar,playerData.stageLevel, 4,self.uiResLoaderCmptCache)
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
        end
    end

end

--[[detailData.duijuName = self:GetDetailName(data.quanFeng, data.changCi ,data.benChangNum)
detailData.name = self:GetDealerUserName(data.dealerUserID)
detailData.isLiuJu = self:GetDealerIsLiuJu(data)
detailData.gameShowType = self:GetDealerGameShowTypeName(gameShowType)
detailData.gameHePaiType = self:GetDealerHePaiTypeName(hePaiType)
detailData.dianBangNum = data.endPoints - data.startPoints
detailData.leiJiDianShu = data.endPoints
detailData.state =  self:GetDealerStateTypeName(data,playerState)]]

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

function M:GetPreciseDecimalRound(nNum, n)
    n = n or 1;
    n = math.floor(n)
    if n < 0 then
        n = 0;
    end
    local format = "%." .. n .. "f"
    return string.format(format, nNum)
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

function M:OnBarChartDatas()
    if nil == self.barChartDatas then
        self.isPlayBarAnimator = true
        self.barChartDatas = {}
        for i,playerData in pairs(self.aiLogResultInfo.players) do
            if playerData.userID == self.selectUserId then
                for i,v in pairs(playerData.handList) do
                    ---@type AIPaiPuAnalysisHandInfoData
                    local handInfoData = v
                    local roundIdx = GameHelper.GetRoundIdx(handInfoData.quanFeng, handInfoData.changCi)
                    local resultValue
                    local fenmu = handInfoData.aiSameNum + handInfoData.aiNotSameNum
                    if fenmu == 0 then
                        resultValue = 0
                    else
                        resultValue = (handInfoData.aiSameNum / fenmu)  * 100
                    end
                    local aiSameValue = self:GetPreciseDecimalRound(resultValue)
                    local barItemData = {}
                    barItemData.name = self:GetBarChartName(roundIdx,handInfoData.benChangNum)
                    barItemData.value = tonumber(aiSameValue)
                    table.insert(self.barChartDatas,barItemData)
                end
            end
        end
    end

    self.curAILogBarChart:UpdateDatas(self.barChartDatas,self.isPlayBarAnimator)
    self.isPlayBarAnimator = false
   --[[ self.curAILogBarChart:UpdateDatas(
            {
                {value = 60,name = "东1"},
                {value = 20,name = "2"},
                {value = 90,name = "3"},
                {value = 10,name = "南1"},
                {value = 80,name = "2"},
                {value = 40,name = "西1"},
                {value = 90,name = "北1"},
                {value = 100,name = "2"},
            }
    )]]

end

function M:OnLineChartDatas()
    self.curAILogLineChart:SetPointEvent(
            function(data)
                self.uiElemsBinder.bubbleTrans.gameObject:SetActive(true)
                self:SetBubblePos(data.playerValueList)
                print("clickHanderActive！！！")
            end,
            function(data)
                self.uiElemsBinder.bubbleTrans.gameObject:SetActive(false)
                print("clickHanderCancle！！！")
            end
    )

    if nil == self.lineChartDatas then
        self.isPlayLineAnimator = true
        self.lineChartDatas = {}
        local playerDataMap = {}
        local playerBenChangMap = {}
        for i,playerData in pairs(self.aiLogResultInfo.players) do
            for index,v in pairs(playerData.handList) do
                ---@type AIPaiPuAnalysisHandInfoData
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
    self.curAILogLineChart:UpdateDatas(self.lineChartDatas,self.viewOrder,self.isPlayLineAnimator,#self.aiLogResultInfo.players)
    self.isPlayLineAnimator = false


    --[[self.curAILogLineChart:UpdateDatas(
            {
                ]]--[[{playerValueList = {25000,45000,-5000,15000},name = "东1"},
                {playerValueList = {18000,36000,20000,18000},name = "2"},
                {playerValueList = {18000,36000,20000,18000},name = "2"},
                {playerValueList = {28000,16000,20000,48000},name = "南1"},
                {playerValueList = {28000,26000,10000,38000},name = "2"},
                {playerValueList = {48000,24000,40000,58000},name = "3"},
                {playerValueList = {28000,26000,50000,38000},name = "西1"},
                {playerValueList = {28000,26000,10000,38000},name = "东1"},
                {playerValueList = {25000,35000,25000,15000},name = "东1"},]]--[[
                {playerValueList = {18000,36000,20000,18000},name = "2"},
                {playerValueList = {28000,16000,20000,48000},name = "南1"},
                {playerValueList = {28000,26000,10000,38000},name = "2"},
                {playerValueList = {48000,24000,40000,58000},name = "3"},
                {playerValueList = {28000,26000,50000,38000},name = "西1"},
                {playerValueList = {28000,66000,10000,18000},name = "北1"},
                {playerValueList = {28000,26000,10000,38000},name = "东1"},
                {playerValueList = {18000,36000,20000,18000},name = "2"},
                {playerValueList = {28000,16000,20000,48000},name = "南1"},
                {playerValueList = {28000,26000,10000,38000},name = "2"},
                {playerValueList = {48000,24000,40000,58000},name = "3"},
                {playerValueList = {28000,26000,50000,38000},name = "西1"},
                {playerValueList = {28000,26000,10000,38000},name = "东1"},
                {playerValueList = {18000,36000,20000,18000},name = "2"},
                {playerValueList = {28000,16000,20000,48000},name = "南1"},
                {playerValueList = {28000,26000,10000,38000},name = "2"},
                {playerValueList = {48000,24000,40000,58000},name = "3"},
                {playerValueList = {28000,26000,50000,38000},name = "西1"},
            }
    )]]
end

function M:RefershLineDetailName()
    --设置头像
    for i,go in pairs(self.lineGroupBinder.itemList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        ---@type AIPaiPuAnalysisPlayerData
        local data = self.aiLogResultInfo.players[i]
        if data == nil then
            binder.go:SetActive(false)
        else
            binder.go:SetActive(true)
            binder.headImg.sprite = UIHelper.LoadHeadSimple(data.roleID,data.skinID,data.model, self.uiResLoaderCmptCache)
            binder.nameText.text = self:GetHideName(data)
            UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,self:GetHideName(data),data.userTag,EnumDefine.NameTagLayoutType.Mid)
            CommonHelper.SetAvatarFrame(data.profileFrameId,binder.frame.transform)
            UITools.RemoveSelfClickHandle(self,binder.headClick)
            UITools.AddSelfClickHandle(self, binder.headClick, self.OnClickHead, data)
        end
      
    end
end

function M:SetBubblePos(playerValueList)
    local mousePos = Input.mousePosition
    local curMousePos = self.UICmera:ScreenToWorldPoint(cache_vec3:Set(mousePos.x, mousePos.y, 0)) --mousePos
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
        if  playerValueList[i] then--
            textCmp.gameObject:SetActive(true)
            textCmp.text = playerValueList[i]
        else
            textCmp.gameObject:SetActive(false)
        end
 
    end
    for index,textCmp in pairs(self.bubbleBinder.playerNameList) do
        local playerDatas = self.aiLogResultInfo.players
        local clickData = playerDatas[index]
        if clickData then
            textCmp.gameObject:SetActive(true)
            textCmp.text = self:GetHideName(clickData)
        else
            textCmp.gameObject:SetActive(false)
        end
    end

    for index,imgCmp in pairs(self.bubbleBinder.headImgList) do
        local playerDatas = self.aiLogResultInfo.players
        local playerData = playerDatas[index]
        if playerData then
            imgCmp.gameObject:SetActive(true)
            imgCmp.sprite = UIHelper.LoadHeadSimple(playerData.roleID, playerData.skinID,playerData.model, self.uiResLoaderCmptCache)
        else
            imgCmp.gameObject:SetActive(false)
        end
    end

    for index,go in pairs(self.bubbleBinder.headbgs) do
        local playerDatas = self.aiLogResultInfo.players
        local playerData = playerDatas[index]
        if playerData then
            go:SetActive(true)
        else
            go:SetActive(false)
        end
    end

    if #self.aiLogResultInfo.players >= 4 then
        self.bubbleBinder.bgRtf.sizeDelta = Vector2.New(304,286)
        self.bubbleBinder.bgRtf.anchoredPosition = Vector2.New(0,0)
    else
        self.bubbleBinder.bgRtf.sizeDelta = Vector2.New(304,216)
        self.bubbleBinder.bgRtf.anchoredPosition = Vector2.New(0,35)
    end


end

function M:OnClickHead(go,data)
    if data and (data.identity == 1 or data.identity==2)  then
        return
    end

    local hideName = self:GetHideName(data) 
    if not self.isHideName then
        hideName = nil
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID,nil,hideName)
end

function M:RefershStartImgList()
    local aiLogResultInfo = self.aiLogResultInfo
    local curLv = aiLogResultInfo.aiStar
    --[[local fenmu = aiLogResultInfo.aiNotSameNum + aiLogResultInfo.aiSameNum
    local aiSameOrignValue
    if fenmu == 0 then
        aiSameOrignValue = 0
    else
        aiSameOrignValue = (aiLogResultInfo.aiSameNum / fenmu) * 100
    end
    local aiSameValue = self:GetPreciseDecimalRound(aiSameOrignValue)
    local value = tonumber(aiSameValue)
    local curLv = aiLogResultInfo.aiStar
    if value == 0 then
        curLv = 0
    elseif value > 0 and value < 35.7 then
        curLv = 1
    elseif value >= 35.7 and value < 48.2 then
        curLv = 2
    elseif value >= 48.2 and value < 55.8 then
        curLv = 3
    elseif value >= 55.8 and value < 61.3 then
        curLv = 4
    elseif value >= 61.3 and value < 67 then
        curLv = 5
    elseif value >= 67 and value < 71.8 then
        curLv = 6
    elseif value >= 71.8 and value < 75 then
        curLv = 7
    elseif value >= 75 and value < 78.1 then
        curLv = 8
    elseif value >= 78.1 and value < 81.8 then
        curLv = 9
    elseif value >= 81.8 and value <= 100 then
        curLv = 10
    end]]
    self:RefershStartImg(self.animRoot2Binder.startImgList, curLv)
    --self:RefershStartImg(self.uiElemsBinder.startImgList, curLv)
    if self.isPlayVideo then
        self.isPlayVideo = false
        local starNum = self:GetStarNum(curLv)
        self.timerTable:Append(function()

            if starNum > 0 and not self.isNotPlayAnimator then
                SoundManager.Play("ai_start_show_"..starNum, SoundType.UI)
                --[[for i=1,starNum do
                    local index = i
                    self.timerTable:Append(function()
                        local videoType = self:GetVideoType(index)
                        SoundManager.Play("ai_start_show_1", videoType)
                    end,(1/6) * i,1)
                end]]
            end
        end,0.9,1)
        return
    end
end

function M:GetVideoType(starLv)
    local videoType
    if starLv == 1 then
        videoType = SoundType.UI
    elseif starLv == 2 then
        videoType = SoundType.Extension
    elseif starLv == 3 then
        videoType = SoundType.UIBg
    elseif starLv == 4 then
        videoType = SoundType.UI
    elseif starLv == 5 then
        videoType = SoundType.Extension
    end
    return videoType
end

function M:GetStarNum(starLv)
    local num = 0
    if starLv <= 0 then
        num = 0
    elseif starLv <= 2 then
        num = 1
    elseif starLv <= 4 then
        num = 2
    elseif starLv <= 6 then
        num = 3
    elseif starLv <= 8 then
        num = 4
    elseif starLv <= 10 then
        num = 5
    end
    return num
end

function M:RefershStartImg(startImgList,curLv)
    for i,starImg in pairs(startImgList) do
        local imgStr,isShowEff = self:GetStarImg(i * 2,curLv)
        starImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AILogSheet", imgStr)
        self.uiElemsBinder.starEffList[i]:SetActive(isShowEff)
    end
end

function M:GetStarImg(startLv,curLv)
    local imgStr,isShowEff
    if curLv >= startLv then
        imgStr = "left_icon_star1"
        isShowEff = true
    elseif curLv >= startLv - 1 then
        imgStr = "left_icon_star2"
        isShowEff = true
    else
        imgStr = "left_icon_star3"
        isShowEff = false
    end
    return imgStr,isShowEff
end

function M:OnClickPlayer(go,index)
    local playerDatas = self.aiLogResultInfo.players
    local clickData = playerDatas[index]
    self.curCheckPlayerData = clickData
    self:OnShowDetailData()
end

function M:OnClickAnalyzeBtn()

    --如果当前已经在牌谱内则不需要请求牌谱数据
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    local resultFun = self.AILogModel:GetResultJumpFun()
    if resultFun and curProceType == EProceStateType.NormalRoom then
        resultFun(self.selectUserId)
    else
        Event.Brocast(InternalEvt.replay_analyze_enter,self.selectUserId)
    end
end

function M:OnClickShareBtn()
    --先隐藏顶部按钮,然后缩放再截图
    self.uiElemsBinder.analyzeBtn:SetActive(false)
    self.uiElemsBinder.shareBtn:SetActive(false)
    self.uiElemsBinder.codeIn:SetActive(true)
    self.uiElemsBinder.fXlinerayGroup:SetActive(false)
    self.timerTable:Append(function()
        GameModules.UIMgr:HideClickEffect()
        local uiCamera = GameModules.UIMgr:GetCamera()
        local texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
        UIHelper.ShowView(UIViewDef.AILogShareScreen,texture)
        self.uiElemsBinder.analyzeBtn:SetActive(true)
        self.uiElemsBinder.shareBtn:SetActive(true)
        self.uiElemsBinder.codeIn:SetActive(false)
        self.uiElemsBinder.fXlinerayGroup:SetActive(true)
    end, 0.005, 1)

end

function M:OnClickHideBtn()
    self.isHideName = not self.isHideName
    self.AILogModel:SetIsHideName(self.isHideName)
    self:OnShowPage()
end

function M:RefershHideBtnState()
    self.uiElemsBinder.notHideFlag:SetActive(not self.isHideName)
    self.uiElemsBinder.hideFlag:SetActive(self.isHideName)
end

function M:OnClickBackBtn()
    self.isShowDetails = false
    self:OnShowPage()
end

function M:OnClickClose()
    self.AILogModel:SetResultJumpFun()
    self:Close()
end

function M:OnClickBubble()
    self.notShowButtle = true
    self.uiElemsBinder.bubble:SetActive(false)
end

function M:OnClickTips(go,index)
    local tipsStr = i18NStr["ai_study_stats_tips"..index]
    
    UIHelper.ShowView(UIViewDef.LeftDirectTips, tipsStr, go.transform.position)
end

--[[function M:CreateTexture2DByFullRT(texture)

    local oldActiveRT = UnityEngine.RenderTexture.active;
    UnityEngine.RenderTexture.active = texture;

    local resultTex = UnityEngine.Texture2D.New(texture.width, texture.height, texFormat, false);
    resultTex.ReadPixels(new Rect(0, 0, texture.width, texture.height), 0, 0);
    resultTex.Apply();

    RenderTexture.active = oldActiveRT;
    return resultTex;
end]]

function M:OnShareActInfo(data)
    local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.AILogShare)
    local activityId = data.activityId
    local taskState = data.taskState
    if activity_data and activityId == 353001 and (taskState == EnumDefine.TaskStatus.Todo or taskState == EnumDefine.TaskStatus.Finish) then
        if not self.notShowButtle then
            self.uiElemsBinder.bubble.gameObject:SetActive(true)
        end
        self.uiElemsBinder.giftIcon:SetActive(true)
    else
        self.uiElemsBinder.bubble.gameObject:SetActive(false)
        self.uiElemsBinder.giftIcon:SetActive(false)
    end
end

function M:OnShareActReceiveAward(rewards)
    self.uiElemsBinder.bubble.gameObject:SetActive(false)
end

function M:GetHideName(data,index)
    log("the data is %s",TableUtil.ToString(data))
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

function M:OnClose()
    self.uiCamera.allowMSAA = false
    self.barChartDatas = nil
    self.lineChartDatas = nil
    self.curAILogLineChart:UnLoadRes()
    self.curAILogBarChart:UnLoadRes()
    self.isShowDetails = false
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.tabList:UpdateName({i18NStr.ai_study_overview_title1,i18NStr.ai_study_overview_title2,i18NStr.ai_study_overview_title3})

    self.uiElemsBinder.hePaiText.text = i18NStr.ai_study_overview_title1_table_tsumoron
    self.uiElemsBinder.liZhiText.text = i18NStr.ai_study_overview_title1_table_riichitenpai_2

end

return M
